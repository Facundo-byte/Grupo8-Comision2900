/**
 * ETL standalone - Clima del momento del partido
 *
 * Flujo:
 *   1. Extract: leer partidos con su sede y coordenadas desde SQL Server
 *   2. Extract externo: consultar Open-Meteo para la fecha del partido
 *   3. Transform: quedarse con la hora exacta del partido (en UTC)
 *   4. Load: insertar/actualizar en Mundial.Clima_Partido
 *
 * Huso horario:
 *   - Mundial.Partido guarda fecha_hora_utc y fecha_hora_local.
 *   - La consulta a Open-Meteo se hace con timezone=UTC y se busca la hora
 *     que coincide con fecha_hora_utc. Así el resultado es correcto sin
 *     importar el huso de la sede (incluido el cambio de horario).
 *   - huso_horario se usa para validar que fecha_hora_local y fecha_hora_utc
 *     sean coherentes; si no lo son, se avisa pero se sigue usando la UTC.
 */

const sql = require("mssql");

const dbConfig = {
  user: process.env.DB_USER || "sa",
  password: process.env.DB_PASSWORD || "superAdmin_0",
  server: process.env.DB_HOST || "localhost",
  port: Number(process.env.DB_PORT || 1433),
  database: process.env.DB_NAME || "MundialDeFutbol",
  options: {
    encrypt: false,
    trustServerCertificate: true,
  },
  pool: { max: 10, min: 0, idleTimeoutMillis: 30000 },
};

// Open-Meteo archive tiene unos días de demora. Si el partido es más viejo
// que esto, se consulta el archivo histórico; si no, el pronóstico.
const DIAS_DEMORA_ARCHIVO = 5;
const TIMEOUT_API_MS = 15000;

/**
 * @description Trae los partidos con los datos de su sede.
 * Las fechas se piden como texto ISO para no depender de la zona horaria
 * con la que el driver de SQL Server construye los objetos Date.
 * @returns {recordset} Partidos a procesar
 */
async function obtenerPartidos(pool) {
  const result = await pool.request().query(`
    SELECT
      p.id_partido,
      p.id_sede,
      CONVERT(VARCHAR(19), p.fecha_hora_utc, 126)   AS fecha_hora_utc,
      CONVERT(VARCHAR(19), p.fecha_hora_local, 126) AS fecha_hora_local,
      s.nombre_estadio,
      s.ciudad,
      s.huso_horario,
      s.latitud,
      s.longitud
    FROM Mundial.Partido p
    JOIN Mundial.Sede s ON s.id_sede = p.id_sede
    WHERE s.latitud IS NOT NULL AND s.longitud IS NOT NULL
    ORDER BY p.fecha_hora_utc, p.id_partido;
  `);

  return result.recordset;
}

/**
 * @description Convierte "UTC-03:00" al offset en minutos (-180).
 * @returns {number|null} Offset en minutos o null si el formato no es válido
 */
function offsetMinutosHuso(husoHorario) {
  const match = /^UTC([+-])(\d{1,2}):?(\d{2})?$/.exec(
    String(husoHorario || "").trim(),
  );
  if (!match) return null;

  const signo = match[1] === "-" ? -1 : 1;
  const horas = Number(match[2]);
  const minutos = Number(match[3] || 0);
  return signo * (horas * 60 + minutos);
}

/**
 * @description Verifica que fecha_hora_local = fecha_hora_utc + offset.
 * @returns {string|null} Descripción del problema o null si está coherente
 */
function validarHusoHorario(partido) {
  const offset = offsetMinutosHuso(partido.huso_horario);
  if (offset === null) {
    return `huso_horario inválido: ${partido.huso_horario}`;
  }

  // Se agrega 'Z' para que ambas fechas se interpreten como UTC y la resta
  // sea puramente aritmética (no influye la zona horaria de la máquina).
  const utcMs = Date.parse(`${partido.fecha_hora_utc}Z`);
  const localMs = Date.parse(`${partido.fecha_hora_local}Z`);

  if (Number.isNaN(utcMs) || Number.isNaN(localMs)) {
    return "fecha del partido inválida";
  }

  const esperadoUtcMs = localMs - offset * 60000;
  if (esperadoUtcMs !== utcMs) {
    return `fecha_hora_local y fecha_hora_utc no cierran con ${partido.huso_horario}`;
  }

  return null;
}

/**
 * @description Hora del partido en el formato que devuelve Open-Meteo:
 * "2026-06-11T16:00".
 */
function claveHoraUtc(fechaHoraUtc) {
  return `${fechaHoraUtc.slice(0, 13)}:00`;
}

/**
 * @description Le pega a la API del clima para la fecha del partido.
 * Usa el endpoint de archivo histórico para partidos ya jugados y el de
 * pronóstico para partidos futuros.
 * @returns {{data: object, fuente: string}} Respuesta y endpoint usado
 */
async function consultarClimaPartido(partido) {
  const fechaPartidoMs = Date.parse(`${partido.fecha_hora_utc}Z`);
  if (Number.isNaN(fechaPartidoMs)) {
    throw new Error(`Fecha inválida del partido: ${partido.fecha_hora_utc}`);
  }

  const diasDeAntiguedad = (Date.now() - fechaPartidoMs) / 86400000;
  const esHistorico = diasDeAntiguedad > DIAS_DEMORA_ARCHIVO;
  const endpoint = esHistorico
    ? "https://archive-api.open-meteo.com/v1/archive"
    : "https://api.open-meteo.com/v1/forecast";
  const fuente = esHistorico
    ? "Open-Meteo Archive"
    : "Open-Meteo Forecast";

  // Se consulta el día UTC del partido. La hora exacta se elige después
  // comparando con fecha_hora_utc.
  const diaUtc = partido.fecha_hora_utc.slice(0, 10);
  const url = new URL(endpoint);
  url.search = new URLSearchParams({
    latitude: partido.latitud,
    longitude: partido.longitud,
    start_date: diaUtc,
    end_date: diaUtc,
    hourly: "temperature_2m,weather_code,wind_speed_10m",
    timezone: "UTC",
  });

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), TIMEOUT_API_MS);

  try {
    const response = await fetch(url, {
      method: "GET",
      signal: controller.signal,
      headers: { Accept: "application/json" },
    });

    if (!response.ok) {
      let detalle = "";
      try {
        const bodyError = await response.text();
        detalle = bodyError ? ` - ${bodyError.slice(0, 200)}` : "";
      } catch {
        // ignorar error leyendo body
      }
      throw new Error(
        `HTTP ${response.status} ${response.statusText}${detalle}`,
      );
    }

    const data = await response.json();
    if (!data || !data.hourly || !Array.isArray(data.hourly.time)) {
      throw new Error("Respuesta inválida de Open-Meteo: falta 'hourly.time'");
    }
    return { data, fuente };
  } catch (err) {
    if (err.name === "AbortError") {
      throw new Error(`Timeout al consultar Open-Meteo (${TIMEOUT_API_MS} ms)`);
    }
    throw new Error(
      `No se pudo consultar clima para el partido ${partido.id_partido} (${partido.nombre_estadio}): ${err.message}`,
    );
  } finally {
    clearTimeout(timeout);
  }
}

/**
 * @description Mapper de variables open-meteo a strings "humanizados"
 * @returns {string} Condicion climatica "humanizada"
 */
function weatherCodeACondicion(code) {
  if (code === null || code === undefined || Number.isNaN(Number(code))) {
    return "Desconocido";
  }

  const c = Number(code);
  const mapa = {
    0: "Despejado",
    1: "Mayormente despejado",
    2: "Parcialmente nublado",
    3: "Nublado",
    45: "Niebla",
    48: "Niebla con escarcha",
    51: "Llovizna ligera",
    53: "Llovizna moderada",
    55: "Llovizna intensa",
    56: "Llovizna helada ligera",
    57: "Llovizna helada intensa",
    61: "Lluvia ligera",
    63: "Lluvia moderada",
    65: "Lluvia intensa",
    66: "Lluvia helada ligera",
    67: "Lluvia helada intensa",
    71: "Nieve ligera",
    73: "Nieve moderada",
    75: "Nieve intensa",
    77: "Granizo fino",
    80: "Chubascos ligeros",
    81: "Chubascos moderados",
    82: "Chubascos violentos",
    85: "Chubascos de nieve ligeros",
    86: "Chubascos de nieve intensos",
    95: "Tormenta",
    96: "Tormenta con granizo leve",
    99: "Tormenta con granizo fuerte",
  };

  return mapa[c] || `Código WMO ${c}`;
}

/**
 * @description Convierte un valor de Open-Meteo a número o null.
 */
function aNumero(valor) {
  if (valor === null || valor === undefined || valor === "") return null;
  const numero = Number(valor);
  return Number.isNaN(numero) ? null : numero;
}

/**
 * @description Se queda con la hora exacta del partido y arma el registro.
 * @returns {object} Registro listo para insertar en Mundial.Clima_Partido
 */
function transformarClimaPartido(partido, respuestaApi, fuente) {
  const hourly = respuestaApi?.hourly;
  if (!hourly || !Array.isArray(hourly.time)) {
    throw new Error("La respuesta de Open-Meteo no contiene datos hourly");
  }

  const horaPartido = claveHoraUtc(partido.fecha_hora_utc);
  const indice = hourly.time.indexOf(horaPartido);

  if (indice === -1) {
    throw new Error(
      `Open-Meteo no devolvió la hora ${horaPartido} para el partido ${partido.id_partido}`,
    );
  }

  const weatherCode = aNumero(hourly.weather_code?.[indice]);

  return {
    id_partido: partido.id_partido,
    id_sede: partido.id_sede,
    fecha_hora_utc: partido.fecha_hora_utc,
    fecha_hora_local: partido.fecha_hora_local,
    huso_horario: partido.huso_horario,
    temperatura_c: aNumero(hourly.temperature_2m?.[indice]),
    viento_kmh: aNumero(hourly.wind_speed_10m?.[indice]),
    weather_code: weatherCode,
    condicion: weatherCodeACondicion(weatherCode),
    fuente,
    json_respuesta: JSON.stringify(respuestaApi),
  };
}

/**
 * @description Upsert en Mundial.Clima_Partido (un registro por partido).
 * @returns {{accion: string}} "insertado" o "actualizado"
 */
async function guardarClimaPartido(pool, clima) {
  const result = await pool
    .request()
    .input("id_partido", sql.Int, clima.id_partido)
    .input("id_sede", sql.Int, clima.id_sede)
    .input("fecha_hora_utc", sql.VarChar(19), clima.fecha_hora_utc)
    .input("fecha_hora_local", sql.VarChar(19), clima.fecha_hora_local)
    .input("huso_horario", sql.VarChar(20), clima.huso_horario)
    .input("temperatura_c", sql.Decimal(5, 2), clima.temperatura_c)
    .input("viento_kmh", sql.Decimal(6, 2), clima.viento_kmh)
    .input("weather_code", sql.Int, clima.weather_code)
    .input("condicion", sql.VarChar(60), clima.condicion)
    .input("fuente", sql.VarChar(30), clima.fuente)
    .input("json_respuesta", sql.NVarChar(sql.MAX), clima.json_respuesta)
    .query(`
      DECLARE @accion VARCHAR(12) = 'actualizado';

      IF EXISTS (SELECT 1 FROM Mundial.Clima_Partido WHERE id_partido = @id_partido)
      BEGIN
        UPDATE Mundial.Clima_Partido
        SET
          id_sede = @id_sede,
          fecha_hora_utc = CONVERT(DATETIME2(0), @fecha_hora_utc, 126),
          fecha_hora_local = CONVERT(DATETIME2(0), @fecha_hora_local, 126),
          huso_horario = @huso_horario,
          fecha_consulta_utc = SYSUTCDATETIME(),
          temperatura_c = @temperatura_c,
          viento_kmh = @viento_kmh,
          weather_code = @weather_code,
          condicion = @condicion,
          fuente = @fuente,
          json_respuesta = @json_respuesta
        WHERE id_partido = @id_partido;
      END
      ELSE
      BEGIN
        SET @accion = 'insertado';

        INSERT INTO Mundial.Clima_Partido (
          id_partido, id_sede, fecha_hora_utc, fecha_hora_local, huso_horario,
          fecha_consulta_utc, temperatura_c, viento_kmh, weather_code,
          condicion, fuente, json_respuesta
        )
        VALUES (
          @id_partido, @id_sede,
          CONVERT(DATETIME2(0), @fecha_hora_utc, 126),
          CONVERT(DATETIME2(0), @fecha_hora_local, 126),
          @huso_horario, SYSUTCDATETIME(), @temperatura_c, @viento_kmh,
          @weather_code, @condicion, @fuente, @json_respuesta
        );
      END

      SELECT @accion AS accion;
    `);

  return { accion: result.recordset[0].accion };
}

/**
 * @description orquestador ETL
 * @returns {*}
 */
async function main() {
  console.log("=== ETL Clima del momento del partido ===");

  let pool;
  const resumen = {
    total: 0,
    ok: 0,
    fallidos: 0,
    insertados: 0,
    actualizados: 0,
  };

  try {
    pool = await sql.connect(dbConfig);
    console.log("Conectado a SQL Server");

    const partidos = await obtenerPartidos(pool);
    resumen.total = partidos.length;
    console.log(`Partidos a procesar: ${partidos.length}`);

    if (partidos.length === 0) {
      console.warn("No hay partidos con sedes que tengan latitud/longitud.");
      return;
    }

    for (const partido of partidos) {
      const etiqueta = `[${partido.id_partido}] ${partido.nombre_estadio} | ${partido.fecha_hora_utc} UTC (${partido.fecha_hora_local} ${partido.huso_horario})`;

      try {
        const problemaHuso = validarHusoHorario(partido);
        if (problemaHuso) {
          console.warn(`AVISO ${etiqueta}: ${problemaHuso}`);
        }

        const { data, fuente } = await consultarClimaPartido(partido);
        const clima = transformarClimaPartido(partido, data, fuente);
        const { accion } = await guardarClimaPartido(pool, clima);

        resumen.ok += 1;
        if (accion === "insertado") resumen.insertados += 1;
        else resumen.actualizados += 1;

        console.log(
          `OK ${etiqueta}: ${clima.temperatura_c}°C, viento ${clima.viento_kmh} km/h, ${clima.condicion} (${accion})`,
        );
      } catch (err) {
        resumen.fallidos += 1;
        console.error(`FAIL ${etiqueta}: ${err.message}`);
        // Continuar con el siguiente partido
      }
    }
  } finally {
    if (pool) {
      await pool.close();
      console.log("Conexión SQL cerrada");
    }
  }

  console.log("=== Resumen ===");
  console.log(resumen);

  if (resumen.fallidos > 0) process.exitCode = 1;
}

main().catch((err) => {
  console.error("ETL falló:", err.message);
  process.exit(1);
});
