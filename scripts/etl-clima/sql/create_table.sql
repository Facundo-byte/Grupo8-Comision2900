/*
  Tablas destino de la ETL de clima.
  Ejecutar una vez antes de correr la ETL. Es idempotente.

  - Mundial.Clima_Sede:    snapshot del clima "actual" de una sede (histórico de consultas).
  - Mundial.Clima_Partido: clima de la hora exacta de cada partido (un registro por partido).
*/
USE MundialDeFutbol;
GO

IF OBJECT_ID(N'Mundial.Clima_Sede', N'U') IS NULL
BEGIN
    CREATE TABLE Mundial.Clima_Sede (
        id_clima            INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Clima_Sede PRIMARY KEY,
        id_sede             INT NOT NULL,
        fecha_consulta_utc  DATETIME2(0) NOT NULL CONSTRAINT DF_Clima_Sede_fecha DEFAULT (SYSUTCDATETIME()),
        temperatura_c       DECIMAL(5,2) NULL,
        viento_kmh          DECIMAL(6,2) NULL,
        weather_code        INT NULL,
        condicion           VARCHAR(60) NULL,
        fuente              VARCHAR(30) NOT NULL CONSTRAINT DF_Clima_Sede_fuente DEFAULT ('Open-Meteo'),
        json_respuesta      NVARCHAR(MAX) NULL,
        CONSTRAINT FK_Clima_Sede_Sede FOREIGN KEY (id_sede) REFERENCES Mundial.Sede(id_sede)
    );

    CREATE INDEX IX_Clima_Sede_sede_fecha
        ON Mundial.Clima_Sede(id_sede, fecha_consulta_utc DESC);
END
GO

IF OBJECT_ID(N'Mundial.Clima_Partido', N'U') IS NULL
BEGIN
    CREATE TABLE Mundial.Clima_Partido (
        id_clima_partido    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Clima_Partido PRIMARY KEY,
        id_partido          INT NOT NULL,
        id_sede             INT NOT NULL,
        -- Momento del partido en UTC (referencia para pedir el clima) y en hora local de la sede.
        fecha_hora_utc      DATETIME2(0) NOT NULL,
        fecha_hora_local    DATETIME2(0) NOT NULL,
        huso_horario        VARCHAR(20) NOT NULL,
        fecha_consulta_utc  DATETIME2(0) NOT NULL CONSTRAINT DF_Clima_Partido_fecha DEFAULT (SYSUTCDATETIME()),
        temperatura_c       DECIMAL(5,2) NULL,
        viento_kmh          DECIMAL(6,2) NULL,
        weather_code        INT NULL,
        condicion           VARCHAR(60) NULL,
        fuente              VARCHAR(30) NOT NULL CONSTRAINT DF_Clima_Partido_fuente DEFAULT ('Open-Meteo'),
        json_respuesta      NVARCHAR(MAX) NULL,
        CONSTRAINT FK_Clima_Partido_Partido FOREIGN KEY (id_partido) REFERENCES Mundial.Partido(id_partido),
        CONSTRAINT FK_Clima_Partido_Sede FOREIGN KEY (id_sede) REFERENCES Mundial.Sede(id_sede)
    );

    -- Un solo registro por partido: la ETL actualiza si ya existe (idempotente).
    CREATE UNIQUE INDEX UX_Clima_Partido_partido
        ON Mundial.Clima_Partido(id_partido);

    CREATE INDEX IX_Clima_Partido_sede_fecha
        ON Mundial.Clima_Partido(id_sede, fecha_hora_utc DESC);
END
GO

-- Consulta rapida para visualizar la tabla con las condiciones climaticas por partido

SELECT p.id_partido, s.nombre_estadio, cp.fecha_hora_utc, cp.fecha_hora_local,
       cp.huso_horario, cp.temperatura_c, cp.viento_kmh, cp.condicion
FROM Mundial.Clima_Partido cp
JOIN Mundial.Partido p ON p.id_partido = cp.id_partido
JOIN Mundial.Sede s ON s.id_sede = cp.id_sede
ORDER BY cp.fecha_hora_utc;