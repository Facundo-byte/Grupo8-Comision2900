/*
    Importacion de sedes desde CSV, compatible con SQL Server en Linux.
    El CSV disponible no contiene coordenadas ni husos horarios. Se dejan
    las coordenadas NULL y se usa el huso horario configurado en Mundial.Pais.
*/

USE MundialDeFutbol;
GO

CREATE OR ALTER PROCEDURE Mundial.sp_importarSedes
    @rutaArchivo NVARCHAR(4000)
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@rutaArchivo)), N'') IS NULL
        THROW 51101, N'La ruta del archivo CSV es obligatoria.', 1;

    CREATE TABLE #SedesCsv (
        key_id NVARCHAR(100),
        stadium_id NVARCHAR(100),
        stadium_name NVARCHAR(400),
        city_name NVARCHAR(400),
        country_name NVARCHAR(200),
        stadium_capacity NVARCHAR(50),
        stadium_wikipedia_link NVARCHAR(2000),
        city_wikipedia_link NVARCHAR(2000)
    );

    DECLARE @sql NVARCHAR(MAX) =
        N'BULK INSERT #SedesCsv FROM N''' + REPLACE(@rutaArchivo, N'''', N'''''') + N'''
          WITH (FORMAT = ''CSV'', FIRSTROW = 2, DATAFILETYPE = ''widechar'', ROWTERMINATOR = ''0x0a00'');';
    EXEC sys.sp_executesql @sql;

    DECLARE @PaisesCsv TABLE (
        nombre_csv NVARCHAR(100) PRIMARY KEY,
        nombre_bd NVARCHAR(100) NOT NULL
    );
    INSERT INTO @PaisesCsv (nombre_csv, nombre_bd) VALUES
        (N'Argentina', N'Argentina'),
        (N'Brazil', N'Brasil'),
        (N'Canada', N'Canadá'),
        (N'Chile', N'Chile'),
        (N'China', N'China'),
        (N'England', N'Inglaterra'),
        (N'France', N'Francia'),
        (N'Germany', N'Alemania'),
        (N'Italy', N'Italia'),
        (N'Japan', N'Japón'),
        (N'Mexico', N'México'),
        (N'Qatar', N'Qatar'),
        (N'Russia', N'Rusia'),
        (N'South Africa', N'Sudáfrica'),
        (N'South Korea', N'Corea del Sur'),
        (N'Spain', N'España'),
        (N'Sweden', N'Suecia'),
        (N'Switzerland', N'Suiza'),
        (N'United States', N'Estados Unidos'),
        (N'Uruguay', N'Uruguay');

    DECLARE @fila INT = 1;
    DECLARE @total INT = (SELECT COUNT(*) FROM #SedesCsv);
    DECLARE @insertadas INT = 0;
    DECLARE @actualizadas INT = 0;
    DECLARE @rechazadas INT = 0;
    DECLARE @nombre NVARCHAR(400);
    DECLARE @ciudad NVARCHAR(400);
    DECLARE @paisCsv NVARCHAR(200);
    DECLARE @idPais INT;
    DECLARE @capacidad INT;
    DECLARE @huso VARCHAR(20);
    DECLARE @idSede INT;
    DECLARE @latitud DECIMAL(9,6);
    DECLARE @longitud DECIMAL(9,6);

    WHILE @fila <= @total
    BEGIN
        SELECT
            @nombre = NULLIF(LTRIM(RTRIM(stadium_name)), N''),
            @ciudad = NULLIF(LTRIM(RTRIM(city_name)), N''),
            @paisCsv = NULLIF(LTRIM(RTRIM(country_name)), N''),
            @capacidad = TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(stadium_capacity)), N''))
        FROM #SedesCsv
        ORDER BY TRY_CONVERT(INT, key_id)
        OFFSET @fila - 1 ROWS FETCH NEXT 1 ROW ONLY;

        SET @idPais = NULL;
        SET @huso = NULL;
        SET @idSede = NULL;
        SET @latitud = NULL;
        SET @longitud = NULL;

        SELECT @idPais = p.id_pais, @huso = p.huso_horario
        FROM @PaisesCsv AS m
        JOIN Mundial.Pais AS p ON p.nombre = m.nombre_bd
        WHERE m.nombre_csv = @paisCsv;

        IF @nombre IS NULL OR LEN(@nombre) > 100
           OR @ciudad IS NULL OR LEN(@ciudad) > 100
           OR @capacidad IS NULL OR @capacidad NOT BETWEEN 1 AND 200000
           OR @idPais IS NULL OR @huso IS NULL
        BEGIN
            PRINT CONCAT(N'Fila CSV ', @fila, N' rechazada: datos incompletos/invalidos o pais sin huso horario: ', COALESCE(@paisCsv, N'(vacio)'), N'.');
            SET @rechazadas += 1;
            SET @fila += 1;
            CONTINUE;
        END;

        SELECT
            @idSede = id_sede,
            @latitud = latitud,
            @longitud = longitud
        FROM Mundial.Sede
        WHERE nombre_estadio = @nombre
          AND ciudad = @ciudad
          AND id_pais = @idPais;

        BEGIN TRY
            IF @idSede IS NULL
            BEGIN
                EXEC Mundial.Sede_Alta
                    @nombre_estadio = @nombre,
                    @ciudad = @ciudad,
                    @id_pais = @idPais,
                    @capacidad = @capacidad,
                    @huso_horario = @huso,
                    @latitud = NULL,
                    @longitud = NULL;
                SET @insertadas += 1;
            END
            ELSE
            BEGIN
                EXEC Mundial.Sede_Modificar
                    @id_sede = @idSede,
                    @nombre_estadio = @nombre,
                    @ciudad = @ciudad,
                    @id_pais = @idPais,
                    @capacidad = @capacidad,
                    @huso_horario = @huso,
                    @latitud = @latitud,
                    @longitud = @longitud;
                SET @actualizadas += 1;
            END;
        END TRY
        BEGIN CATCH
            PRINT CONCAT(N'Fila CSV ', @fila, N' (', COALESCE(@nombre, N'(sin estadio)'), N'): ', ERROR_MESSAGE());
            SET @rechazadas += 1;
        END CATCH;

        SET @fila += 1;
    END;

    SELECT @total AS filas_csv,
           @insertadas AS sedes_insertadas,
           @actualizadas AS sedes_actualizadas,
           @rechazadas AS filas_rechazadas;
END;
GO
