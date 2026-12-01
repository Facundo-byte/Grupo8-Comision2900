/*
  Tabla destino del scraping de la nómina de oficiales del Mundial 2026.
  Fuente: Wikipedia - "2026 FIFA World Cup officials".
  Script idempotente: se puede ejecutar varias veces.
*/
USE MundialDeFutbol;
GO

IF OBJECT_ID(N'Mundial.Oficial_Mundial', N'U') IS NULL
BEGIN
    CREATE TABLE Mundial.Oficial_Mundial (
        id_oficial          INT IDENTITY(1,1) NOT NULL
                            CONSTRAINT PK_Oficial_Mundial PRIMARY KEY,
        anio_mundial        INT NOT NULL
                            CONSTRAINT DF_Oficial_Mundial_anio DEFAULT (2026),
        -- NVARCHAR para conservar tildes y caracteres como č, ž, ñ.
        nombre              NVARCHAR(120) NOT NULL,
        pais                NVARCHAR(60) NOT NULL,
        confederacion       NVARCHAR(10) NOT NULL,
        rol                 NVARCHAR(30) NOT NULL,
        partidos_asignados  NVARCHAR(MAX) NULL,
        fuente_url          NVARCHAR(300) NOT NULL,
        fecha_scraping_utc  DATETIME2(0) NOT NULL
                            CONSTRAINT DF_Oficial_Mundial_fecha DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT CK_Oficial_Mundial_rol CHECK (
            rol IN (N'Árbitro', N'Árbitro asistente', N'VAR')
        ),
        CONSTRAINT CK_Oficial_Mundial_confederacion CHECK (
            confederacion IN ('AFC', 'CAF', 'CONCACAF', 'CONMEBOL', 'OFC', 'UEFA')
        )
    );

    -- Evita duplicados al volver a correr el scraper.
    CREATE UNIQUE INDEX UX_Oficial_Mundial_nombre
        ON Mundial.Oficial_Mundial (anio_mundial, nombre, pais, rol);
END
GO

SELECT * FROM Mundial.Oficial_Mundial