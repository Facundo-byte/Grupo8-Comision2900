# TP Bases de Datos Aplicadas - Mundial de Fútbol 

Repositorio de la entrega del **Grupo 8 (Comisión 2900)** para la materia **Bases de Datos Aplicadas (UNLaM)**.

El proyecto implementa el modelo completo de gestión para un Mundial de Fútbol en **MS SQL Server** bajo la base de datos `MundialDeFutbol`, separando las tablas en el esquema `Mundial` y los procedimientos almacenados en `MfSPabm`.

---

## Modelo de Datos (DER)

Diagrama Entidad-Relación implementado para el sistema:

![Diagrama Entidad-Relación - Mundial de Fútbol](imagen/der.jpg)
---

## Cómo está organizado el repo

Para que sea fácil de seguir y corregir, los scripts ejecutables tienen prefijos numéricos que indican su orden. Los SQL auxiliares sin número se ejecutan después de crear las tablas (`02`).

* **Raíz (`01` y `02`):** Creación de la base de datos, esquemas, tablas, claves e índices.
* **`ABMs/` (`03` al `23`):** Procedimientos almacenados de Alta, Baja y Modificación para todas las entidades del modelo (Selecciones, Jugadores, Partidos, Incidencias, Árbitros, Formaciones y Espacios Publicitarios).
* **`SPs/` (`24` al `27`):** Reglas de negocio principales (designación arbitral sin conflicto de nacionalidad, carga de formaciones, acumulación de tarjetas amarillas y priorización de los 4 espacios publicitarios según rating/prime time).
* **`seeds/` (`28` al `32`):** Juegos de datos iniciales para poblar las tablas y poder probar el sistema de punta a punta.
* **`test/` (`33` al `52`):** Scripts de prueba (relación 1:1 con cada ABM y SP) que verifican tanto los casos felices como las validaciones y errores esperados.

## Dependencias Node (npm workspaces)

Los tres proyectos Node (`app-abm-jugador`, `scripts/etl-clima` y `scripts/scraping-oficiales`) comparten un único `node_modules` y un único `package-lock.json` en la raíz mediante **npm workspaces**.

```bash
# una sola vez, desde la raíz del repo
npm install
```

Comandos desde la raíz:

```bash
npm run start:abm          # app ABM de Jugador (http://localhost:3001)
npm run etl:clima          # ETL de clima por partido
npm run scrape:oficiales   # scraping de oficiales del Mundial
```

Cada carpeta conserva su `package.json` para declarar sus propias dependencias y scripts, pero **no hace falta ejecutar `npm install` dentro de cada una**: Node resuelve los módulos desde el `node_modules` de la raíz.

---

## Orden de ejecución en SSMS

Para levantar la base desde cero, abrí los archivos en **SQL Server Management Studio** y ejecutalos respetando esta secuencia:

| Orden | Ubicación / Archivo | Descripción |
| :--- | :--- | :--- |
| **01** | `01_Bdd_Esquema.sql` | Crea la BD `MundialDeFutbol` y los esquemas `Mundial` y `MfSPabm`. |
| **02** | `02_tablas_creacion.sql` | Crea todas las tablas, restricciones e índices *(es re-ejecutable)*. |
| **03 - 07** | `ABMs/03_...` a `07_...` | ABMs de País, Selección, Lista de Convocados, Jugador y Altas/Bajas. |
| **08 - 12** | `ABMs/08_...` a `12_...` | ABMs de Partido, Gol, Tarjeta, Expulsión y Sustitución. |
| **13 - 14** | `ABMs/13_...` y `14_...` | ABMs de Cuerpo Técnico y Posición. |
| **15 - 19** | `ABMs/15_...` a `19_...` | ABMs de Confederación, Sede, Árbitro, Idioma y Terna Arbitral. |
| **20 - 23** | `ABMs/20_...` a `23_...` | ABMs de Esquema, Formación, Jugador-Formación y Espacio Publicitario. |
| **24** | `SPs/24_SP_Designacion_Arbitral.sql` | Asigna ternas arbitrales validando que no haya conflicto de nacionalidad. |
| **25** | `SPs/25_SP_Reglas_Negocio.sql` | Carga de formación completa, cuerpo técnico en lote e historial de titularidad. |
| **26** | `SPs/26_SP_Acumulacion_Tarjetas.sql` | Registra amonestaciones/expulsiones y calcula suspensiones por acumulación. |
| **27** | `SPs/27_SP_Priorizacion_Publicidad.sql` | Simula franjas de *prime time* y asigna los 4 espacios publicitarios por prioridad. |
| **28** | `seeds/28_seed_selecciones.sql` | Carga inicial de países y selecciones. |
| **29** | `seeds/29_seed_convocados_jugadores.sql` | Carga inicial de listas de convocados y planteles. |
| **30** | `seeds/30_seed_arbitros_infra.sql` | Carga inicial de confederaciones, sedes, árbitros e idiomas. |
| **31** | `seeds/31_seed_partidos.sql` | Carga inicial de partidos de ejemplo. |
| **30 *(bis)*** | `seeds/30_seed_arbitros_infra.sql` | **Volver a correr** para generar las ternas arbitrales sobre los partidos recién cargados. |
| **32** | `seeds/32_seed_posiciones_y_esquemas.sql` | Carga inicial de posiciones y esquemas tácticos. |
| **33 - 52** | `test/33_...` a `52_...` | Batería de pruebas 1:1 para validar el funcionamiento de todos los SPs. |

El ejecutor `node scripts/run-all.js` descubre recursivamente todos los archivos `.sql`, incluidos tests, seguridad y entregas posteriores, y los ejecuta por el número del nombre. Los dos SQL auxiliares sin número se ejecutan después de `02`. El seed `30` se repite después de `31` para generar las ternas de los partidos; los permisos se reaplican después de crear los ABM `65` a `70`. Usá `--dry-run` para revisar el orden sin conectarse a SQL Server. Los errores SQL hacen fallar el comando y se registran junto con el archivo y la duración; `--continue-on-error` permite continuar, pero el proceso termina con código distinto de cero si hubo fallos.

**Atención:** la carga es destructiva: `02_tablas_creacion.sql` elimina y recrea las tablas incluso con `--skip-reset`; esa opción solo evita borrar y volver a crear la base de datos.

## Entrega 6 — Importación CSV de sedes

`SPs/53_SP_ImportacionCSV.sql` instala `Mundial.sp_importarSedes`, que importa `datasets/stadiums.csv` en `Mundial.Sede` usando `BULK INSERT`, sin OLE Automation. El ejecutor `node scripts/run-all.js` convierte el CSV UTF-8 a UTF-16, lo copia al contenedor e invoca el procedimiento después de cargar los países y las sedes base. Las columnas de estadio y ciudad son Unicode para preservar nombres internacionales. La importación inserta o actualiza por estadio, ciudad y país, por lo que repetirla no duplica sedes.

El CSV no incluye coordenadas ni husos horarios. Las coordenadas se guardan como `NULL` y el huso horario se toma del país; en países con varios husos horarios, ese valor es aproximado. Para invocar el procedimiento manualmente, `@rutaArchivo` debe ser una ruta que el proceso de SQL Server pueda leer.

## Entrega 9 — Datasets y scraping

El TP trabaja con datasets en distintos formatos:

| Dataset | Formato | Origen | Destino |
|---|---|---|---|
| Sedes | CSV | `datasets/sedes_mundial_2026.csv` | `Mundial.Sede` |
| Partidos | CSV | `datasets/partidos_mundial_2026.csv` | `Mundial.Partido` |
| Sedes | XML | `datasets/sedes_mundial_2026.xml` | `Mundial.Sede` |
| Partidos | XML | `datasets/partidos_mundial_2026.xml` | `Mundial.Partido` |
| Oficiales del Mundial 2026 | **HTML (scraping)** | Wikipedia | `Mundial.Oficial_Mundial` |

El dataset de oficiales **no** se descarga como archivo: se obtiene por
scraping de la página
[2026 FIFA World Cup officials](https://en.wikipedia.org/wiki/2026_FIFA_World_Cup_officials)
y se carga en `Mundial.Oficial_Mundial` (árbitros, asistentes y VAR).

Instrucciones, técnica utilizada y verificación:
[`scripts/scraping-oficiales/README.md`](scripts/scraping-oficiales/README.md).

El scraper además **carga los oficiales en `Mundial.Arbitro`** y los vincula
con `Mundial.Pais` y `Mundial.Confederacion`, exponiendo todo en
`Mundial.VW_Oficiales_Integrados`. Los 169 oficiales scrapeados (árbitros,
asistentes y VAR) quedan en `Mundial.Arbitro`: 12 ya existían en el modelo y
157 se crearon desde la fuente. Como Wikipedia no trae fecha de nacimiento ni
idioma, esas dos columnas son opcionales para los registros importados (`NULL`),
mientras que el ABM manual sigue exigiéndolas.

La tabla `Mundial.Oficial_Mundial` y la vista se crean desde
`node scripts/run-all.js` (pipeline canónico), al igual que el resto de las
tablas; no hay scripts de migración sueltos.

```bash
# 1) reconstruir la BD completa (incluye la tabla y la vista del scraping)
node scripts/run-all.js

# 2) dependencias Node (una sola vez) y ejecución del scraper
npm install
npm run scrape:oficiales
```
