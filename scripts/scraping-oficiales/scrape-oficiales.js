/**
 * Scraping - Nómina de oficiales del Mundial 2026
 *
 * Fuente: Wikipedia, artículo "2026 FIFA World Cup officials".
 * Página:  https://en.wikipedia.org/wiki/2026_FIFA_World_Cup_officials
 *
 * Técnica:
 *   1. Se consulta la API de MediaWiki (action=parse, prop=text) para obtener
 *      el HTML ya renderizado del artículo (más estable que scrapear la página
 *      completa, que tiene navegación, scripts y plantillas).
 *   2. Se parsea el HTML con Cheerio.
 *   3. Se recorren las tablas "wikitable". La primera columna (confederación)
 *      usa rowspan, así que se arrastra el valor a las filas siguientes.
 *   4. Los asistentes vienen separados por <br> dentro de una misma celda.
 *   5. Se normalizan nombres, países, roles y se hace upsert en
 *      Mundial.Oficial_Mundial.
 *
 * Uso:
 *   node scrape-oficiales.js
 *
 * Requiere:
 *   - Node.js 18+ (fetch nativo)
 *   - npm install
 *   - Haber ejecutado sql/create_table.sql
 */

const cheerio = require("cheerio");
const sql = require("mssql");

const ANIO_MUNDIAL = 2026;
const PAGINA_WIKIPEDIA = "2026_FIFA_World_Cup_officials";
const URL_FUENTE = `https://en.wikipedia.org/wiki/${PAGINA_WIKIPEDIA}`;
const API_WIKIPEDIA = "https://en.wikipedia.org/w/api.php";
const TIMEOUT_MS = 20000;
const USER_AGENT =
  "TP-BBDD-UNLaM-Grupo8/1.0 (scraping academico; contacto: grupo8@example.com)";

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

/**
 * @description Descarga el HTML renderizado del artículo desde la API de MediaWiki.
 * @returns {string} HTML del contenido del artículo
 */
async function obtenerHtml() {
  const url = new URL(API_WIKIPEDIA);
  url.search = new URLSearchParams({
    action: "parse",
    page: PAGINA_WIKIPEDIA,
    prop: "text",
    format: "json",
    formatversion: "2",
  });

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), TIMEOUT_MS);

  try {
    const response = await fetch(url, {
      method: "GET",
      signal: controller.signal,
      headers: {
        Accept: "application/json",
        "User-Agent": USER_AGENT,
      },
    });

    if (!response.ok) {
      throw new Error(`HTTP ${response.status} ${response.statusText}`);
    }

    const data = await response.json();
    if (!data?.parse?.text) {
      throw new Error("La respuesta de Wikipedia no contiene parse.text");
    }

    return data.parse.text;
  } catch (err) {
    if (err.name === "AbortError") {
      throw new Error(`Timeout al consultar Wikipedia (${TIMEOUT_MS} ms)`);
    }
    throw new Error(`No se pudo obtener el HTML de Wikipedia: ${err.message}`);
  } finally {
    clearTimeout(timeout);
  }
}

/**
 * @description Normaliza espacios y quita notas tipo [nl] o [a].
 */
function limpiarTexto(texto) {
  return String(texto || "")
    .replace(/\u00a0/g, " ")
    .replace(/\[[^\]]*\]/g, "")
    .replace(/\s+/g, " ")
    .trim();
}

/**
 * @description Devuelve el texto de una celda separando por <br>.
 * Se usa para las celdas que contienen varios asistentes.
 * @returns {string[]} Líneas limpias
 */
function lineasDeCelda($, celda) {
  const copia = $(celda).clone();
  copia.find("br").replaceWith("\n");

  return copia
    .text()
    .split("\n")
    .map(limpiarTexto)
    .filter(Boolean);
}

/**
 * @description Separa "Nombre Apellido (País)" en nombre y país.
 * @returns {{nombre: string, pais: string}}
 */
function parsearPersona(texto) {
  const limpio = limpiarTexto(texto);
  const match = /^(.*)\s+\(([^()]+)\)$/.exec(limpio);

  if (!match) {
    return { nombre: limpio, pais: "Sin dato" };
  }

  return {
    nombre: limpiarTexto(match[1]),
    pais: limpiarTexto(match[2]),
  };
}

/**
 * @description Los partidos vienen concatenados ("A–B (Group G)C–D (Group H)").
 * Se separan con "; " para que el dato quede legible.
 */
function separarPartidos(texto) {
  const limpio = limpiarTexto(texto);
  if (!limpio) return null;

  return limpio.replace(/\)\s*(?=[A-ZÁÉÍÓÚÑ])/g, "); ").replace(/;\s*$/, "");
}

/**
 * @description Busca la tabla cuyo encabezado contiene un texto dado.
 */
function buscarTabla($, tablas, textoCabecera) {
  return tablas.find((tabla) => {
    const encabezado = limpiarTexto(
      $(tabla).find("tr").first().text(),
    );
    return encabezado.includes(textoCabecera);
  });
}

/**
 * @description Recorre una tabla con la primera columna (confederación) usando
 * rowspan y llama a un callback por cada fila de datos.
 */
function recorrerFilas($, tabla, callback) {
  let confederacion = null;
  let filasPendientes = 0;

  $(tabla)
    .find("tr")
    .each((_, fila) => {
      const celdas = $(fila).children("th,td").toArray();
      if (celdas.length === 0) return;

      // Fila de encabezado: todas las celdas son <th>.
      const esEncabezado = celdas.every(
        (celda) => celda.tagName.toLowerCase() === "th",
      );
      if (esEncabezado) return;

      let indice = 0;

      if (filasPendientes > 0) {
        // La celda de confederación está "prestada" de una fila anterior.
        filasPendientes -= 1;
      } else {
        confederacion = limpiarTexto($(celdas[0]).text());
        const rowspan = Number($(celdas[0]).attr("rowspan") || 1);
        filasPendientes = Number.isFinite(rowspan) && rowspan > 1
          ? rowspan - 1
          : 0;
        indice = 1;
      }

      if (!confederacion) return;
      callback(celdas.slice(indice), confederacion);
    });
}

/**
 * @description Extrae árbitros, asistentes y VAR de las dos tablas del artículo.
 * @returns {object[]} Registros normalizados
 */
function extraerOficiales($) {
  const tablas = $("table.wikitable").toArray();
  if (tablas.length < 2) {
    throw new Error(
      `Se esperaban al menos 2 tablas y se encontraron ${tablas.length}`,
    );
  }

  const tablaArbitros = buscarTabla($, tablas, "Referees");
  const tablaVar = buscarTabla($, tablas, "Video assistant referee");

  if (!tablaArbitros || !tablaVar) {
    throw new Error("No se encontraron las tablas de árbitros o de VAR");
  }

  const registros = [];
  const vistos = new Set();

  function agregar(registro) {
    if (!registro.nombre) return;

    const clave = `${registro.nombre}|${registro.pais}|${registro.rol}`.toLowerCase();
    if (vistos.has(clave)) return;
    vistos.add(clave);
    registros.push(registro);
  }

  // Tabla 1: árbitros y asistentes.
  // Columnas: [árbitro, asistentes, partidos como árbitro, cuarto árbitro].
  recorrerFilas($, tablaArbitros, (celdas, confederacion) => {
    const arbitro = parsearPersona($(celdas[0]).text());
    agregar({
      nombre: arbitro.nombre,
      pais: arbitro.pais,
      confederacion,
      rol: "Árbitro",
      partidos_asignados: armarPartidos(
        separarPartidos($(celdas[2]).text()),
        separarPartidos($(celdas[3]).text()),
      ),
    });

    for (const linea of lineasDeCelda($, celdas[1])) {
      const asistente = parsearPersona(linea);
      agregar({
        nombre: asistente.nombre,
        pais: asistente.pais,
        confederacion,
        rol: "Árbitro asistente",
        partidos_asignados: null,
      });
    }
  });

  // Tabla 2: video assistant referees.
  // Columnas: [nombre].
  recorrerFilas($, tablaVar, (celdas, confederacion) => {
    const varOficial = parsearPersona($(celdas[0]).text());
    agregar({
      nombre: varOficial.nombre,
      pais: varOficial.pais,
      confederacion,
      rol: "VAR",
      partidos_asignados: null,
    });
  });

  return registros;
}

/**
 * @description Une los partidos dirigidos como árbitro y como cuarto árbitro.
 */
function armarPartidos(comoArbitro, comoCuarto) {
  const partes = [];

  if (comoArbitro) partes.push(`Árbitro: ${comoArbitro}`);
  if (comoCuarto) partes.push(`Cuarto árbitro: ${comoCuarto}`);

  return partes.length > 0 ? partes.join(" | ") : null;
}

/**
 * @description Inserta o actualiza los registros en Mundial.Oficial_Mundial.
 * @returns {{insertados: number, actualizados: number}}
 */
async function guardarOficiales(pool, registros) {
  const resumen = { insertados: 0, actualizados: 0 };
  const transaction = new sql.Transaction(pool);

  await transaction.begin();

  try {
    for (const registro of registros) {
      const result = await new sql.Request(transaction)
        .input("anio_mundial", sql.Int, ANIO_MUNDIAL)
        .input("nombre", sql.NVarChar(120), registro.nombre)
        .input("pais", sql.NVarChar(60), registro.pais)
        .input("confederacion", sql.NVarChar(10), registro.confederacion)
        .input("rol", sql.NVarChar(30), registro.rol)
        .input(
          "partidos_asignados",
          sql.NVarChar(sql.MAX),
          registro.partidos_asignados,
        )
        .input("fuente_url", sql.NVarChar(300), URL_FUENTE)
        .query(`
          IF EXISTS (
            SELECT 1
            FROM Mundial.Oficial_Mundial
            WHERE anio_mundial = @anio_mundial
              AND nombre = @nombre
              AND pais = @pais
              AND rol = @rol
          )
          BEGIN
            UPDATE Mundial.Oficial_Mundial
            SET
              confederacion = @confederacion,
              partidos_asignados = @partidos_asignados,
              fuente_url = @fuente_url,
              fecha_scraping_utc = SYSUTCDATETIME()
            WHERE anio_mundial = @anio_mundial
              AND nombre = @nombre
              AND pais = @pais
              AND rol = @rol;

            SELECT 'actualizado' AS accion;
          END
          ELSE
          BEGIN
            INSERT INTO Mundial.Oficial_Mundial (
              anio_mundial, nombre, pais, confederacion, rol,
              partidos_asignados, fuente_url, fecha_scraping_utc
            )
            VALUES (
              @anio_mundial, @nombre, @pais, @confederacion, @rol,
              @partidos_asignados, @fuente_url, SYSUTCDATETIME()
            );

            SELECT 'insertado' AS accion;
          END
        `);

      if (result.recordset[0].accion === "insertado") resumen.insertados += 1;
      else resumen.actualizados += 1;
    }

    await transaction.commit();
    return resumen;
  } catch (err) {
    await transaction.rollback();
    throw err;
  }
}

function contarPor(items, campo) {
  return items.reduce((acc, item) => {
    acc[item[campo]] = (acc[item[campo]] || 0) + 1;
    return acc;
  }, {});
}

async function main() {
  console.log("=== Scraping de oficiales del Mundial 2026 ===");
  console.log(`Fuente: ${URL_FUENTE}`);

  const html = await obtenerHtml();
  console.log(`HTML descargado: ${html.length} caracteres`);

  const $ = cheerio.load(html);
  const registros = extraerOficiales($);

  console.log(`Oficiales extraídos: ${registros.length}`);
  console.log("Por rol:", contarPor(registros, "rol"));
  console.log("Por confederación:", contarPor(registros, "confederacion"));

  const sinPais = registros.filter((r) => r.pais === "Sin dato");
  if (sinPais.length > 0) {
    console.warn(
      `Aviso: ${sinPais.length} oficiales sin país detectado:`,
      sinPais.map((r) => r.nombre),
    );
  }

  let pool;
  try {
    pool = await sql.connect(dbConfig);
    console.log("Conectado a SQL Server");

    const resumen = await guardarOficiales(pool, registros);
    console.log("=== Resumen ===");
    console.log({
      total: registros.length,
      insertados: resumen.insertados,
      actualizados: resumen.actualizados,
    });
  } finally {
    if (pool) {
      await pool.close();
      console.log("Conexión SQL cerrada");
    }
  }
}

main().catch((err) => {
  console.error("Scraping falló:", err.message);
  process.exit(1);
});
