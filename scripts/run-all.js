#!/usr/bin/env node
/**
 * Ejecuta todos los scripts SQL del repositorio en orden numérico.
 *
 * Uso:
 *   node scripts/run-all.js
 *   node scripts/run-all.js --skip-reset
 *   node scripts/run-all.js --db MundialDeFutbol --container mssql
 *   node scripts/run-all.js --continue-on-error
 *   node scripts/run-all.js --dry-run
 *
 * Requiere: Docker, contenedor SQL Server corriendo, Node.js.
 */
const { spawnSync } = require("child_process");
const fs = require("fs");
const os = require("os");
const path = require("path");

const ROOT = path.resolve(__dirname, "..");
const args = process.argv.slice(2);

function getArg(name, def) {
  const i = args.indexOf(name);
  if (i === -1) return def;
  return args[i + 1] && !args[i + 1].startsWith("--") ? args[i + 1] : def;
}

const hasFlag = (name) => args.includes(name);
const DB = getArg("--db", process.env.MSSQL_DB || "MundialDeFutbol");
const CONTAINER = getArg("--container", process.env.MSSQL_CONTAINER || "mssql");
const SA_PASSWORD = getArg(
  "--password",
  process.env.MSSQL_SA_PASSWORD || "superAdmin_0",
);
const SQLCMD = "/opt/mssql-tools18/bin/sqlcmd";
const SKIP_RESET = hasFlag("--skip-reset");
const CONTINUE_ON_ERROR = hasFlag("--continue-on-error");
const DRY_RUN = hasFlag("--dry-run");
const SYSTEM_DATABASES = new Set(["master", "model", "msdb", "tempdb"]);

function numericPrefix(file) {
  const match = path.basename(file).match(/^(\d+)(?:[_\-.]|$)/);
  return match ? Number(match[1]) : null;
}

function collectSqlFiles(dir = ROOT) {
  const files = [];
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.isDirectory() && [".git", "node_modules"].includes(entry.name)) {
      continue;
    }

    const abs = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      files.push(...collectSqlFiles(abs));
    } else if (entry.isFile() && entry.name.toLowerCase().endsWith(".sql")) {
      files.push(path.relative(ROOT, abs).split(path.sep).join("/"));
    }
  }
  return files;
}

function getExecutionPlan() {
  const files = collectSqlFiles();
  const numbered = files
    .map((file) => ({ file, number: numericPrefix(file) }))
    .filter((entry) => entry.number !== null)
    .sort(
      (a, b) =>
        a.number - b.number || a.file.localeCompare(b.file, "en"),
    );
  const unnumbered = files
    .filter((file) => numericPrefix(file) === null)
    .sort((a, b) => a.localeCompare(b, "en"));

  if (
    numbered[0]?.number !== 1 ||
    numbered[0]?.file !== "01_Bdd_Esquema.sql" ||
    numbered[1]?.number !== 2 ||
    numbered[1]?.file !== "02_tablas_creacion.sql"
  ) {
    throw new Error(
      "Se esperaba que 01_Bdd_Esquema.sql y 02_tablas_creacion.sql fueran los primeros scripts numerados.",
    );
  }

  return [
    ...numbered.slice(0, 2),
    ...unnumbered.map((file) => ({ file, number: null })),
    ...numbered.slice(2),
  ];
}

function runCommand(command, commandArgs, options = {}) {
  const result = spawnSync(command, commandArgs, {
    stdio: "inherit",
    ...options,
  });
  if (result.error) throw result.error;
  return { status: result.status ?? 1, signal: result.signal };
}

function getSqlcmdArgs(db) {
  return [
    SQLCMD,
    "-C",
    "-S",
    "localhost",
    "-U",
    "sa",
    "-P",
    SA_PASSWORD,
    "-d",
    db,
    "-b",
    "-r",
    "1",
    "-V",
    "11",
    "-I",
  ];
}

function sqlcmd(db, sql) {
  const result = runCommand("docker", [
    "exec",
    CONTAINER,
    ...getSqlcmdArgs(db),
    "-Q",
    sql,
  ]);
  if (result.status !== 0) {
    throw new Error(
      `sqlcmd falló (db=${db}, exit=${result.status}${result.signal ? `, signal=${result.signal}` : ""})`,
    );
  }
}

function runFile(file, db, label) {
  const abs = path.resolve(ROOT, file);
  if (!fs.existsSync(abs)) throw new Error(`No existe el archivo SQL: ${abs}`);

  const startedAt = Date.now();
  const tmp = `/tmp/grupo8-run-all-${process.pid}-${label.replace(/[^a-zA-Z0-9-]/g, "-")}-${path.basename(file)}`;
  console.log(
    `\n[${new Date().toISOString()}] INICIO ${label}: ${file} (DB=${db})`,
  );

  try {
    const copy = runCommand("docker", ["cp", abs, `${CONTAINER}:${tmp}`]);
    if (copy.status !== 0) {
      throw new Error(
        `docker cp falló para ${file} (exit=${copy.status}${copy.signal ? `, signal=${copy.signal}` : ""})`,
      );
    }

    const result = runCommand("docker", [
      "exec",
      CONTAINER,
      ...getSqlcmdArgs(db),
      "-f",
      "65001",
      "-i",
      tmp,
    ]);
    if (result.status !== 0) {
      throw new Error(
        `sqlcmd falló para ${file} (exit=${result.status}${result.signal ? `, signal=${result.signal}` : ""})`,
      );
    }

    console.log(
      `[${new Date().toISOString()}] OK ${label}: ${file} (${Date.now() - startedAt} ms)`,
    );
  } finally {
    const cleanup = spawnSync(
      "docker",
      ["exec", "-u", "0", CONTAINER, "rm", "-f", tmp],
      { stdio: "ignore" },
    );
    if (cleanup.error || cleanup.status !== 0) {
      console.warn(
        `⚠ No se pudo limpiar el temporal de ${file}${cleanup.error ? `: ${cleanup.error.message}` : ` (exit=${cleanup.status})`}`,
      );
    }
  }
}

function importStadiumCsv(label) {
  const file = path.resolve(ROOT, "datasets/stadiums.csv");
  if (!fs.existsSync(file)) {
    throw new Error(`No existe el CSV de sedes: ${file}`);
  }

  const tmp = `/tmp/grupo8-run-all-${process.pid}-stadiums.csv`;
  const localTmp = path.join(os.tmpdir(), `grupo8-run-all-${process.pid}-stadiums-utf16.csv`);
  const startedAt = Date.now();
  console.log(
    `\n[${new Date().toISOString()}] INICIO ${label}: datasets/stadiums.csv (DB=${DB})`,
  );

  try {
    const csvUtf16 = Buffer.from(fs.readFileSync(file, "utf8"), "utf16le");
    fs.writeFileSync(localTmp, Buffer.concat([Buffer.from([0xff, 0xfe]), csvUtf16]));

    const copy = runCommand("docker", ["cp", localTmp, `${CONTAINER}:${tmp}`]);
    if (copy.status !== 0) {
      throw new Error(
        `docker cp falló para datasets/stadiums.csv (exit=${copy.status}${copy.signal ? `, signal=${copy.signal}` : ""})`,
      );
    }

    sqlcmd(
      DB,
      `EXEC Mundial.sp_importarSedes @rutaArchivo=N'${tmp.replace(/'/g, "''")}';`,
    );
    console.log(
      `[${new Date().toISOString()}] OK ${label}: datasets/stadiums.csv (${Date.now() - startedAt} ms)`,
    );
  } finally {
    const cleanup = spawnSync(
      "docker",
      ["exec", "-u", "0", CONTAINER, "rm", "-f", tmp],
      { stdio: "ignore" },
    );
    if (cleanup.error || cleanup.status !== 0) {
      console.warn(
        `⚠ No se pudo limpiar el temporal del CSV${cleanup.error ? `: ${cleanup.error.message}` : ` (exit=${cleanup.status})`}`,
      );
    }
    fs.rmSync(localTmp, { force: true });
  }
}

function resetDatabase() {
  const dbLiteral = DB.replace(/'/g, "''");
  const dbIdentifier = `[${DB.replace(/]/g, "]]")}]`;
  console.log(`\n[${new Date().toISOString()}] Reiniciando la base ${DB}`);
  sqlcmd(
    "master",
    `
IF DB_ID(N'${dbLiteral}') IS NOT NULL
BEGIN
    ALTER DATABASE ${dbIdentifier} SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ${dbIdentifier};
END;
CREATE DATABASE ${dbIdentifier};
`,
  );
}

function printPlan(plan) {
  console.log("=== Plan de ejecución SQL (dry-run; no se modifica la base) ===");
  console.log(`DB=${DB} CONTAINER=${CONTAINER} SKIP_RESET=${SKIP_RESET}`);
  console.log(
    SKIP_RESET
      ? "Se omitiría el borrado/recreación de la base, pero 02_tablas_creacion.sql igual elimina y recrea las tablas."
      : `Se borraría y recrearía la base ${DB}.`,
  );
  plan.forEach((entry, index) => {
    const targetDb = entry.number === 1 ? "master" : DB;
    const number =
      entry.number === null ? "setup" : String(entry.number).padStart(2, "0");
    console.log(`${String(index + 1).padStart(2, "0")}. [${number}] DB=${targetDb} ${entry.file}`);
    if (entry.file === "seeds/31_seed_partidos.sql") {
      console.log("    -> [bis] seeds/30_seed_arbitros_infra.sql (genera ternas para los partidos)");
    }
    if (entry.file === "56_CreacionDatos.sql") {
      console.log("    -> [CSV] datasets/stadiums.csv -> Mundial.Sede");
    }
    if (entry.number === 70) {
      console.log("    -> [permisos] EXEC MfSeguridad.CrearRoles (permisos de ABMs 65-70)");
    }
  });
}

function main() {
  if (!DB || DB.length > 128 || DB.includes("\0")) {
    throw new Error("El nombre de la base debe tener entre 1 y 128 caracteres.");
  }
  if (SYSTEM_DATABASES.has(DB.toLowerCase())) {
    throw new Error(`No se permite usar una base de sistema como destino: ${DB}`);
  }

  const plan = getExecutionPlan();
  if (DRY_RUN) {
    printPlan(plan);
    return;
  }

  console.log("=== TP Mundial de Fútbol - carga completa ===");
  console.log(`DB=${DB} CONTAINER=${CONTAINER} SKIP_RESET=${SKIP_RESET}`);
  console.log(`Se encontraron ${plan.length} archivos SQL.`);

  if (!SKIP_RESET) resetDatabase();

  const failures = [];
  const seed30 = plan.find(
    (entry) => entry.file === "seeds/30_seed_arbitros_infra.sql",
  );
  let securityInstalled = false;
  let seed30Succeeded = false;

  function executeStep(file, db, label) {
    try {
      runFile(file, db, label);
      return true;
    } catch (error) {
      failures.push({ label, message: error.message });
      if (!CONTINUE_ON_ERROR) throw error;
      console.error(`\n❌ ${error.message}`);
      console.warn("⚠ Se continúa por --continue-on-error.");
      return false;
    }
  }

  plan.forEach((entry, index) => {
    const db = entry.number === 1 ? "master" : DB;
    const label = `${index + 1}/${plan.length}`;
    const succeeded = executeStep(entry.file, db, label);

    if (entry.number === 62 && succeeded) securityInstalled = true;
    if (entry.file === "seeds/30_seed_arbitros_infra.sql") {
      seed30Succeeded = succeeded;
    }

    if (entry.file === "seeds/31_seed_partidos.sql" && seed30 && seed30Succeeded) {
      executeStep(
        seed30.file,
        DB,
        `${index + 1}/${plan.length} bis (ternas arbitrales)`,
      );
    }

    if (entry.file === "56_CreacionDatos.sql" && succeeded) {
      const csvLabel = `${index + 1}/${plan.length} bis (importación CSV de sedes)`;
      try {
        importStadiumCsv(csvLabel);
      } catch (error) {
        failures.push({ label: csvLabel, message: error.message });
        if (!CONTINUE_ON_ERROR) throw error;
        console.error(`\n❌ ${error.message}`);
        console.warn("⚠ Se continúa por --continue-on-error.");
      }
    }

    if (entry.number === 70 && securityInstalled) {
      const startedAt = Date.now();
      const label = "reaplicación de permisos de seguridad";
      console.log(`\n[${new Date().toISOString()}] INICIO ${label}`);
      try {
        sqlcmd(DB, "EXEC MfSeguridad.CrearRoles;");
        console.log(
          `[${new Date().toISOString()}] OK ${label} (${Date.now() - startedAt} ms)`,
        );
      } catch (error) {
        failures.push({ label, message: error.message });
        if (!CONTINUE_ON_ERROR) throw error;
        console.error(`\n❌ ${error.message}`);
        console.warn("⚠ Se continúa por --continue-on-error.");
      }
    }
  });

  if (failures.length > 0) {
    console.error(`\n❌ Finalizó con ${failures.length} paso(s) fallido(s):`);
    for (const failure of failures) {
      console.error(`  - ${failure.label}: ${failure.message}`);
    }
    process.exitCode = 1;
    return;
  }

  console.log("\n✅ Carga completa finalizada.");
  console.log(
    `Verificá los conteos de Mundial.Sede, Mundial.Arbitro, Mundial.Partido y Mundial.Gol en ${DB}.`,
  );
}

try {
  main();
} catch (error) {
  console.error(`\n❌ ${error.message}`);
  process.exitCode = 1;
}
