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
 * País en inglés (Wikipedia) -> nombre usado por Mundial.Pais.
 * Se usan los nombres ya cargados por el TP (México, Japón, Paises Bajos, ...).
 */
const PAISES_A_ESPANOL = {
  Algeria: "Argelia",
  Angola: "Angola",
  Argentina: "Argentina",
  Australia: "Australia",
  Belgium: "Bélgica",
  Brazil: "Brasil",
  Cameroon: "Camerún",
  Canada: "Canadá",
  Chile: "Chile",
  China: "China",
  Colombia: "Colombia",
  "Costa Rica": "Costa Rica",
  Croatia: "Croacia",
  Egypt: "Egipto",
  "El Salvador": "El Salvador",
  England: "Inglaterra",
  France: "Francia",
  Gabon: "Gabón",
  Germany: "Alemania",
  Honduras: "Honduras",
  Italy: "Italia",
  Jamaica: "Jamaica",
  Japan: "Japón",
  Jordan: "Jordania",
  Mauritania: "Mauritania",
  Mexico: "México",
  Morocco: "Marruecos",
  Netherlands: "Paises Bajos",
  "New Zealand": "Nueva Zelanda",
  Nicaragua: "Nicaragua",
  Norway: "Noruega",
  Paraguay: "Paraguay",
  Peru: "Perú",
  Poland: "Polonia",
  Portugal: "Portugal",
  Qatar: "Qatar",
  Romania: "Rumania",
  "Saudi Arabia": "Arabia Saudita",
  Slovenia: "Eslovenia",
  "South Africa": "Sudáfrica",
  Spain: "España",
  Sweden: "Suecia",
  Switzerland: "Suiza",
  "Trinidad and Tobago": "Trinidad y Tobago",
  "United Arab Emirates": "Emiratos Árabes Unidos",
  "United States": "Estados Unidos",
  Uruguay: "Uruguay",
  Uzbekistan: "Uzbekistán",
  Venezuela: "Venezuela",
};

/**
 * Nombres del scraping que no coinciden literalmente con los del modelo.
 * Ejemplo: el modelo tiene "César Ramos" y Wikipedia "César Arturo Ramos".
 */
const ALIAS_ARBITROS = {
  "cesar arturo ramos": "cesar ramos",
};

/**
 * @description Quita tildes y signos para comparar nombres del scraping con
 * los del modelo (Vinčić / Vincic, Clément / Clement, etc.).
 */
function normalizarNombre(texto) {
  return String(texto || "")
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .replace(/[^a-z0-9 ]/g, " ")
    .replace(/\s+/g, " ")
    .trim();
}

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
 * @description Lee del modelo los IDs con los que se va a vincular el scraping.
 */
async function cargarReferencias(pool) {
  const [paises, confederaciones, arbitros] = await Promise.all([
    pool.request().query("SELECT id_pais, nombre FROM Mundial.Pais"),
    pool
      .request()
      .query("SELECT id_confederacion, sigla FROM Mundial.Confederacion"),
    pool
      .request()
      .query("SELECT id_arbitro, nombre, apellido FROM Mundial.Arbitro"),
  ]);

  return {
    paises: new Map(paises.recordset.map((p) => [p.nombre, p.id_pais])),
    paisesNorm: new Map(
      paises.recordset.map((p) => [normalizarNombre(p.nombre), p.id_pais]),
    ),
    confederaciones: new Map(
      confederaciones.recordset.map((c) => [c.sigla, c.id_confederacion]),
    ),
    // Clave: "nombre apellido" sin tildes, en minúsculas.
    arbitros: new Map(
      arbitros.recordset.map((a) => [
        normalizarNombre(`${a.nombre} ${a.apellido}`),
        a.id_arbitro,
      ]),
    ),
  };
}

/**
 * @description Devuelve el id_pais del país del scraping. Si no existe en el
 * modelo lo da de alta con el SP MfSPabm.altaPais (sin inventar huso ni PBI).
 */
async function obtenerIdPais(transaction, refs, paisIngles, paisesCreados) {
  const nombreModelo = PAISES_A_ESPANOL[paisIngles] || paisIngles;
  const claveNorm = normalizarNombre(nombreModelo);

  if (refs.paises.has(nombreModelo)) return refs.paises.get(nombreModelo);
  if (refs.paisesNorm.has(claveNorm)) {
    const id = refs.paisesNorm.get(claveNorm);
    refs.paises.set(nombreModelo, id);
    return id;
  }

  await new sql.Request(transaction)
    .input("nombrePais", sql.NVarChar(60), nombreModelo)
    .execute("MfSPabm.altaPais");

  const resultado = await new sql.Request(transaction)
    .input("nombre", sql.NVarChar(60), nombreModelo)
    .query("SELECT id_pais FROM Mundial.Pais WHERE nombre = @nombre");

  const id = resultado.recordset[0]?.id_pais ?? null;
  if (id !== null) {
    refs.paises.set(nombreModelo, id);
    refs.paisesNorm.set(claveNorm, id);
    paisesCreados.push(nombreModelo);
  }

  return id;
}

/**
 * @description Separa "Nombre Apellido" en las dos columnas del modelo.
 * Todas las personas del artículo tienen al menos dos palabras.
 */
function dividirNombre(nombreCompleto) {
  const partes = nombreCompleto.trim().split(/\s+/);
  if (partes.length === 1) return { nombre: partes[0], apellido: partes[0] };

  return {
    nombre: partes[0],
    apellido: partes.slice(1).join(" "),
  };
}

/**
 * @description Busca el oficial en Mundial.Arbitro por nombre normalizado y,
 * si no existe, lo da de alta con los datos que sí trae la fuente.
 * fecha_nacimiento e id_idioma quedan en NULL: no se inventan datos.
 * @returns {number} id_arbitro
 */
async function obtenerOCrearArbitro(
  transaction,
  refs,
  registro,
  idPais,
  idConfederacion,
  arbitrosCreados,
) {
  const nombreNorm = normalizarNombre(registro.nombre);
  const clave = ALIAS_ARBITROS[nombreNorm] || nombreNorm;

  if (refs.arbitros.has(clave)) return refs.arbitros.get(clave);

  const { nombre, apellido } = dividirNombre(registro.nombre);
  const resultado = await new sql.Request(transaction)
    .input("nombre", sql.NVarChar(50), nombre)
    .input("apellido", sql.NVarChar(50), apellido)
    .input("id_pais", sql.Int, idPais)
    .input("id_confederacion", sql.Int, idConfederacion)
    .query(`
      INSERT INTO Mundial.Arbitro (
        nombre, apellido, fecha_nacimiento,
        id_pais, id_confederacion, id_idioma, categoria, habilitado
      )
      OUTPUT INSERTED.id_arbitro
      VALUES (
        @nombre, @apellido, NULL,
        @id_pais, @id_confederacion, NULL, 'FIFA', 1
      );
    `);

  const idArbitro = resultado.recordset[0].id_arbitro;
  refs.arbitros.set(clave, idArbitro);
  arbitrosCreados.push({ nombre: registro.nombre, id_arbitro: idArbitro });

  return idArbitro;
}

/**
 * @description Inserta o actualiza los registros en Mundial.Oficial_Mundial,
 * cargando también las FK al modelo (país, confederación y árbitro).
 * @returns {{insertados: number, actualizados: number, paisesCreados: string[], vinculados: object}}
 */
async function guardarOficiales(pool, registros) {
  const resumen = {
    insertados: 0,
    actualizados: 0,
    paisesCreados: [],
    arbitrosCreados: [],
    vinculados: { pais: 0, confederacion: 0, arbitro: 0 },
  };
  const refs = await cargarReferencias(pool);
  const transaction = new sql.Transaction(pool);

  await transaction.begin();

  try {
    const datos = [];

    for (const registro of registros) {
      const idPais =
        registro.pais === "Sin dato"
          ? null
          : await obtenerIdPais(
              transaction,
              refs,
              registro.pais,
              resumen.paisesCreados,
            );

      const idConfederacion =
        refs.confederaciones.get(registro.confederacion) || null;
      const idArbitro = await obtenerOCrearArbitro(
        transaction,
        refs,
        registro,
        idPais,
        idConfederacion,
        resumen.arbitrosCreados,
      );

      datos.push({
        ...registro,
        idPais,
        idConfederacion,
        idArbitro,
      });
    }

    for (const dato of datos) {
      const result = await new sql.Request(transaction)
        .input("anio_mundial", sql.Int, ANIO_MUNDIAL)
        .input("nombre", sql.NVarChar(120), dato.nombre)
        .input("pais", sql.NVarChar(60), dato.pais)
        .input("confederacion", sql.NVarChar(10), dato.confederacion)
        .input("rol", sql.NVarChar(30), dato.rol)
        .input(
          "partidos_asignados",
          sql.NVarChar(sql.MAX),
          dato.partidos_asignados,
        )
        .input("fuente_url", sql.NVarChar(300), URL_FUENTE)
        .input("id_pais", sql.Int, dato.idPais)
        .input("id_confederacion", sql.Int, dato.idConfederacion)
        .input("id_arbitro", sql.Int, dato.idArbitro)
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
              id_pais = @id_pais,
              id_confederacion = @id_confederacion,
              id_arbitro = @id_arbitro,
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
              partidos_asignados, fuente_url,
              id_pais, id_confederacion, id_arbitro, fecha_scraping_utc
            )
            VALUES (
              @anio_mundial, @nombre, @pais, @confederacion, @rol,
              @partidos_asignados, @fuente_url,
              @id_pais, @id_confederacion, @id_arbitro, SYSUTCDATETIME()
            );

            SELECT 'insertado' AS accion;
          END
        `);

      if (result.recordset[0].accion === "insertado") resumen.insertados += 1;
      else resumen.actualizados += 1;

      if (dato.idPais !== null) resumen.vinculados.pais += 1;
      if (dato.idConfederacion !== null) resumen.vinculados.confederacion += 1;
      if (dato.idArbitro !== null) resumen.vinculados.arbitro += 1;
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
    console.log("=== Integración con el modelo ===");
    console.log({
      paisesCreados: resumen.paisesCreados.length,
      arbitrosCreados: resumen.arbitrosCreados.length,
      vinculados: resumen.vinculados,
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
