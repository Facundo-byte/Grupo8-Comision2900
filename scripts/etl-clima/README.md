# ETL Clima del Momento del Partido

ETL standalone en Node.js que consulta **Open-Meteo** y guarda en SQL Server el
clima de la **hora exacta de cada partido**, teniendo en cuenta el huso horario
de la sede.

## Estructura

```text
scripts/etl-clima/
├── etl-clima.js
├── package.json
├── .env.example
├── README.md
└── sql/
    └── create_table.sql
```

## Modelo de datos

`Mundial.Clima_Partido` (un registro por partido):

| Columna | Descripción |
|---|---|
| `id_partido` | FK a `Mundial.Partido`, único |
| `id_sede` | FK a `Mundial.Sede` |
| `fecha_hora_utc` | Momento del partido en UTC (se usa para pedir el clima) |
| `fecha_hora_local` | Momento del partido en hora local de la sede |
| `huso_horario` | Huso de la sede, ej. `UTC-03:00` |
| `temperatura_c` | Temperatura a esa hora |
| `viento_kmh` | Viento a esa hora |
| `weather_code` / `condicion` | Código WMO y texto legible |
| `fuente` | `Open-Meteo Archive` o `Open-Meteo Forecast` |
| `json_respuesta` | Respuesta original de la API (auditoría) |

`Mundial.Clima_Sede` sigue existiendo para el clima "actual" por sede, pero este
ETL ya no la usa.

## Huso horario: cómo se resuelve

`Mundial.Partido` ya guarda `fecha_hora_utc` y `fecha_hora_local`. La ETL:

1. Pide a Open-Meteo el día del partido con `timezone=UTC`.
2. Busca en `hourly.time` la hora que coincide exactamente con
   `fecha_hora_utc` (formato `YYYY-MM-DDTHH:00`).
3. Usa `huso_horario` solo para validar que
   `fecha_hora_local = fecha_hora_utc + offset`; si no coincide, avisa pero
   continúa con la UTC.

Así no hay ambigüedad por zonas horarias ni cambios de horario estacional.

## Preparación

1. Crear las tablas (una vez; el script es idempotente):

```bash
./db/run.sh -d MundialDeFutbol Grupo8-Comision2900/scripts/etl-clima/sql/create_table.sql
```

2. Instalar dependencias (una sola vez, desde la raíz del repo):

```bash
npm install
```

3. Configurar variables de entorno (opcional, tiene defaults):

```bash
cp scripts/etl-clima/.env.example scripts/etl-clima/.env
# ajustar si hace falta y ejecutar con --env-file
```

## Ejecutar

Desde la raíz del repo:

```bash
npm run etl:clima
# o directo
node scripts/etl-clima/etl-clima.js
# con variables desde .env (Node 20+)
node --env-file=scripts/etl-clima/.env scripts/etl-clima/etl-clima.js
```

Se puede correr varias veces: el ETL hace upsert por `id_partido`.

## API usada

Open-Meteo no requiere API key.

- Partidos jugados: `https://archive-api.open-meteo.com/v1/archive`
- Partidos futuros (hasta ~16 días): `https://api.open-meteo.com/v1/forecast`

Parámetros:

```text
latitude=<lat>&longitude=<lon>
&start_date=<YYYY-MM-DD>&end_date=<YYYY-MM-DD>
&hourly=temperature_2m,weather_code,wind_speed_10m
&timezone=UTC
```

## Consulta de ejemplo

```sql
SELECT
    p.id_partido,
    s.nombre_estadio,
    cp.fecha_hora_local,
    cp.huso_horario,
    cp.temperatura_c,
    cp.viento_kmh,
    cp.condicion
FROM Mundial.Clima_Partido cp
JOIN Mundial.Partido p ON p.id_partido = cp.id_partido
JOIN Mundial.Sede s ON s.id_sede = cp.id_sede
ORDER BY cp.fecha_hora_utc;
```
