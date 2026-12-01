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
    └── create_table.sql    # tabla Mundial.Oficial_Mundial
```

## Preparación

1. Crear la tabla destino (idempotente):

```bash
# desde la raíz del repo
./db/run.sh -d MundialDeFutbol Grupo8-Comision2900/scripts/scraping-oficiales/sql/create_table.sql
```

2. Instalar dependencias (una sola vez, desde la raíz del repo):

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
```

Si se vuelve a ejecutar, no duplica: devuelve `insertados: 0` y
`actualizados: 169`.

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
```

## Relación con el modelo del TP

`Mundial.Oficial_Mundial` es una tabla complementaria. No se inserta
directamente en `Mundial.Arbitro` porque la fuente **no** trae fecha de
nacimiento ni idioma, que son columnas obligatorias de esa tabla. La tabla
scrapeada permite validar/enriquecer la nómina y queda disponible para reportes
o para una futura conciliación por nombre y país.
