# Scraping — Nómina de oficiales del Mundial 2026

Dataset obtenido por **scraping** de Wikipedia y cargado en SQL Server.
Forma parte del requisito de importar al menos un dataset que **no** esté
disponible como CSV/XML/JSON descargable.

## Página de origen

- Artículo: **2026 FIFA World Cup officials**
- URL: <https://en.wikipedia.org/wiki/2026_FIFA_World_Cup_officials>
- API usada: <https://en.wikipedia.org/w/api.php>
- Licencia del contenido: CC BY-SA 4.0 (se cita la fuente en la tabla).

## Qué se obtiene

La página lista los oficiales designados para el Mundial 2026:

| Rol | Cantidad |
|---|---:|
| Árbitros | 51 |
| Árbitros asistentes | 88 |
| VAR | 30 |
| **Total** | **169** |

> FIFA había anunciado 52 árbitros, pero Omar Artan fue desafectado antes del
> torneo; por eso la tabla renderizada tiene 51.

Cada registro guarda: nombre, país, confederación, rol, partidos asignados
(cuando corresponde), URL de origen y fecha de scraping.

## Por qué scraping

No existe un archivo CSV/XML/JSON oficial descargable con esta nómina. FIFA
publica la lista como PDF y la página de fixture es dinámica; Wikipedia expone
la misma información en tablas HTML, pero no como dataset descargable. Por eso
se descarga el HTML renderizado y se parsean sus tablas.

## Técnica de scraping

1. **Descarga vía API de MediaWiki** (`action=parse&prop=text`), no la página
   completa. Así se obtiene solo el HTML del artículo, sin menús ni scripts.
2. **Parseo con [Cheerio](https://cheerio.js.org/)**, que permite recorrer el
   DOM con una API tipo jQuery.
3. **Manejo de `rowspan`**: la primera columna (confederación) abarca varias
   filas. El script arrastra el valor de la fila anterior para no perderlo.
4. **Celdas con varios valores**: la columna de asistentes trae varios nombres
   separados por `<br>`. Se clona la celda, se reemplazan los `<br>` por saltos
   de línea y se procesa cada nombre.
5. **Normalización**:
   - se quitan notas de Wikipedia tipo `[nl]`;
   - se separa `Nombre Apellido (País)` con una expresión regular;
   - se normalizan espacios y se separan los partidos concatenados con `; `.
6. **Carga idempotente**: por cada registro se hace `UPDATE` si ya existe
   (`anio_mundial + nombre + pais + rol`) o `INSERT` si no. Todo dentro de una
   transacción.
7. **Unicode**: la tabla y los parámetros usan `NVARCHAR` para conservar
   tildes y caracteres como `č`, `ž` o `ñ` (con `VARCHAR` el driver los enviaba
   en CP1252 y se perdían).

## Estructura

```text
scripts/scraping-oficiales/
├── scrape-oficiales.js     # scraper + carga a SQL Server
├── package.json            # dependencias: cheerio, mssql
├── .gitignore
├── README.md
└── sql/
    └── create_table.sql   # Mundial.Oficial_Mundial + VW_Oficiales_Integrados
```

## Preparación

La tabla y la vista se crean desde el pipeline canónico. No hay scripts de
migración sueltos: `scripts/run-all.js` ejecuta `sql/create_table.sql` justo
después de `02_tablas_creacion.sql`.

```bash
# desde la raíz del repo, reconstruye la BD completa
node scripts/run-all.js
```

Ese único `create_table.sql` crea `Mundial.Oficial_Mundial` con sus FK y la
vista `Mundial.VW_Oficiales_Integrados`. Los cambios que necesita
`Mundial.Arbitro` (`fecha_nacimiento` e `id_idioma` opcionales, y
`nombre`/`apellido` en `NVARCHAR` para no perder `č`/`ž`) ya están en
`02_tablas_creacion.sql`.

Si la base ya está cargada y no querés reconstruirla, alcanza con ejecutar
directamente el mismo script (es idempotente):

```bash
cd /home/gonzacardozo/UNLaM/BBDDAplicada
./db/run.sh -d MundialDeFutbol Grupo8-Comision2900/scripts/scraping-oficiales/sql/create_table.sql
```

Instalar dependencias (una sola vez, desde la raíz del repo):

```bash
npm install
```

## Ejecutar

Desde la raíz del repo:

```bash
npm run scrape:oficiales
# o directo
node scripts/scraping-oficiales/scrape-oficiales.js
```

Salida esperada (resumida):

```text
=== Scraping de oficiales del Mundial 2026 ===
Fuente: https://en.wikipedia.org/wiki/2026_FIFA_World_Cup_officials
HTML descargado: 165493 caracteres
Oficiales extraídos: 169
Por rol: { 'Árbitro': 51, 'Árbitro asistente': 88, VAR: 30 }
Por confederación: { AFC: 25, CAF: 19, CONCACAF: 28, CONMEBOL: 40, OFC: 2, UEFA: 55 }
=== Resumen ===
{ total: 169, insertados: 169, actualizados: 0 }
=== Integración con el modelo ===
{
  paisesCreados: 22,
  arbitrosCreados: 157,
  vinculados: { pais: 169, confederacion: 169, arbitro: 169 }
}
```

Si se vuelve a ejecutar, no duplica: devuelve `insertados: 0`,
`actualizados: 169`, `paisesCreados: 0` y `arbitrosCreados: 0`.

## Verificación

```sql
SELECT rol, COUNT(*) AS cantidad
FROM Mundial.Oficial_Mundial
GROUP BY rol
ORDER BY rol;

SELECT confederacion, COUNT(*) AS cantidad
FROM Mundial.Oficial_Mundial
GROUP BY confederacion
ORDER BY confederacion;

SELECT TOP 10 nombre, pais, confederacion, rol, partidos_asignados
FROM Mundial.Oficial_Mundial
ORDER BY id_oficial;

-- Integración con el modelo
SELECT rol,
       COUNT(*) AS total,
       COUNT(id_pais) AS con_pais,
       COUNT(id_confederacion) AS con_confederacion,
       COUNT(id_arbitro) AS con_arbitro
FROM Mundial.Oficial_Mundial
GROUP BY rol
ORDER BY rol;

SELECT COUNT(*) AS total_arbitros,
       SUM(CASE WHEN fecha_nacimiento IS NULL THEN 1 ELSE 0 END) AS sin_fecha
FROM Mundial.Arbitro;

SELECT origen_arbitro, COUNT(*) AS cantidad
FROM Mundial.VW_Oficiales_Integrados
GROUP BY origen_arbitro;
```

Resultado actual:

| Rol | Total | Con país | Con confederación | Con `id_arbitro` |
|---|---:|---:|---:|---:|
| Árbitro | 51 | 51 | 51 | 51 |
| Árbitro asistente | 88 | 88 | 88 | 88 |
| VAR | 30 | 30 | 30 | 30 |

`Mundial.Arbitro` pasó de 16 a 173 filas: 12 ya existían en el modelo y 157 se
crearon desde el scraping (`origen_arbitro = 'Scraping'` en la vista).

## Relación con el modelo del TP

El dataset scrapeado **no** queda aislado: `Mundial.Oficial_Mundial` tiene FK a:

- `Mundial.Pais` (`id_pais`): el país en inglés de Wikipedia se traduce al
  nombre usado por el modelo. Si el país no existía, se da de alta con
  `MfSPabm.altaPais` (sin inventar huso horario ni PBI).
- `Mundial.Confederacion` (`id_confederacion`): por sigla (AFC, CAF, etc.).
- `Mundial.Arbitro` (`id_arbitro`): por nombre normalizado (sin tildes y en
  minúsculas), con un alias para `César Arturo Ramos` → `César Ramos`.

La vista `Mundial.VW_Oficiales_Integrados` expone los tres lados: nombre y país
scrapeados, país y confederación del modelo, y el oficial en `Mundial.Arbitro`,
con una columna `origen_arbitro` que distingue `Modelo` de `Scraping`.

### Carga en `Mundial.Arbitro`

Los 169 oficiales (51 árbitros, 88 asistentes y 30 VAR) se dan de alta en
`Mundial.Arbitro` con:

- `nombre` / `apellido`: primera palabra y resto del nombre scrapeado.
- `id_pais` / `id_confederacion`: los resueltos arriba.
- `categoria = 'FIFA'` y `habilitado = 1`: corresponden a una nómina mundialista.
- `fecha_nacimiento = NULL` e `id_idioma = NULL`: la fuente no los trae y no se
  inventan. El ABM manual (`MfSPabm.Arbitro_Alta`) sigue exigiéndolos, así que
  se pueden completar después desde la app o desde SQL sin romper validaciones.

Antes de insertar se busca por nombre normalizado para no duplicar a los 12
árbitros del modelo que ya figuraban en la lista (`César Arturo Ramos` se
resuelve al `César Ramos` existente). Los otros 4 del modelo —Daniele Orsato,
Felix Brych, Victor Gomes y Matthew Conger— no aparecen en la nómina 2026.

Cambio mínimo en el modelo: `02_tablas_creacion.sql` define
`fecha_nacimiento` e `id_idioma` como `NULL` y `nombre`/`apellido` como
`NVARCHAR(50)`. No hay scripts de migración separados.
