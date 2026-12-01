/*
  Tabla destino del scraping de la nómina de oficiales del Mundial 2026 y
  vista que la integra con el modelo del TP.
  Fuente: Wikipedia - "2026 FIFA World Cup officials".
  Script idempotente: se puede ejecutar varias veces.

  Se ejecuta desde scripts/run-all.js, después de 02_tablas_creacion.sql.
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
        -- Enlaces con el modelo del TP (se completan en el scraping).
        id_pais             INT NULL
                            CONSTRAINT FK_Oficial_Mundial_Pais
                            REFERENCES Mundial.Pais (id_pais),
        id_confederacion    INT NULL
                            CONSTRAINT FK_Oficial_Mundial_Confederacion
                            REFERENCES Mundial.Confederacion (id_confederacion),
        id_arbitro          INT NULL
                            CONSTRAINT FK_Oficial_Mundial_Arbitro
                            REFERENCES Mundial.Arbitro (id_arbitro),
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

CREATE OR ALTER VIEW Mundial.VW_Oficiales_Integrados
AS
SELECT
    o.id_oficial,
    o.anio_mundial,
    o.nombre AS nombre_oficial,
    o.pais AS pais_scraping,
    p.nombre AS pais_modelo,
    c.sigla AS confederacion,
    c.nombre AS confederacion_nombre,
    o.rol,
    o.partidos_asignados,
    o.id_arbitro,
    CONCAT(a.nombre, N' ', a.apellido) AS arbitro_modelo,
    CASE WHEN a.fecha_nacimiento IS NULL THEN N'Scraping' ELSE N'Modelo' END
        AS origen_arbitro,
    a.fecha_nacimiento,
    o.fuente_url,
    o.fecha_scraping_utc
FROM Mundial.Oficial_Mundial AS o
LEFT JOIN Mundial.Pais AS p ON p.id_pais = o.id_pais
LEFT JOIN Mundial.Confederacion AS c ON c.id_confederacion = o.id_confederacion
LEFT JOIN Mundial.Arbitro AS a ON a.id_arbitro = o.id_arbitro;
GO
