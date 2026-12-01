/*
    Universidad Nacional de La Matanza
    Materia: 3641 - Bases de Datos Aplicada
    Grupo: 8
    Integrantes: Facundo David Iascas, Ramiro Javier De Rogatis, Gonzalo Daniel Cardozo, Thiago Dal Secco
    Descripcion: Importación de sedes y partidos con BULK INSERT.
*/

USE MundialDeFutbol
GO

EXEC sp_configure 'show advanced options', 1 -- Comandos para poder usar la API 
RECONFIGURE;
GO

EXEC sp_configure 'Ole Automation Procedures', 1;
RECONFIGURE
GO

CREATE OR ALTER PROCEDURE Mundial.sp_importarSedes
	@rutaArchivo NVARCHAR(4000) 
AS
BEGIN
	-- Creo una tabla temporal en la que voy a hacer el BULK INSERT
	CREATE TABLE #TEMP_Sedes (
        fila_key_id NVARCHAR(MAX),
        stadium_id NVARCHAR(MAX),
        stadium_name NVARCHAR(MAX),
        city_name NVARCHAR(MAX),
        country_name NVARCHAR(MAX),
        stadium_capacity NVARCHAR(MAX),
        stadium_wikipedia_link NVARCHAR(MAX),
		city_wikipedia_link NVARCHAR(MAX)
    );

	-- Me fijo que haya mandado la ruta
	IF NULLIF(TRIM(@rutaArchivo), N'') IS NULL
    THROW 51101, N'La ruta del archivo CSV es obligatoria.', 1;

	-- Importo lo del CSV en la tabla temporal que cree antes usando el parametro del SP (Tengo que hacerlo asi para poder usar el paremetro como ruta
	DECLARE @sql NVARCHAR(MAX) = N'
		BULK INSERT #TEMP_Sedes
		FROM N''' + REPLACE(@rutaArchivo, N'''', N'''''') + N'''
		WITH (
			FORMAT = ''CSV'',
			FIRSTROW = 2,
			FIELDTERMINATOR = '','',
			ROWTERMINATOR = ''0x0A'',
			CODEPAGE = ''65001''
		);';

	EXEC sys.sp_executesql @sql; -- Ejecuto el procedimiento anterior

	ALTER TABLE #TEMP_Sedes ADD Fila INT IDENTITY(1,1); -- Le agrego esto por si el CSV tiene saltos

	DECLARE @Fila INT = 1; -- Fila que voy a usar en el while
	DECLARE @UltimaFila INT = (SELECT MAX(Fila) FROM #TEMP_Sedes);

	DECLARE @id_pais INT;
	DECLARE @nombre_estadio NVARCHAR(400);
    DECLARE @ciudad         NVARCHAR(400); -- Declaro las variables
    DECLARE @paisCsv        NVARCHAR(400);
    DECLARE @capacidad      INT;
    DECLARE @id_sede        INT = NULL;
	DECLARE @idEstadio NVARCHAR(400);
	DECLARE @mensaje NVARCHAR(1000);

	DECLARE @zona_horaria_windows VARCHAR(200);
	DECLARE @zona_horaria VARCHAR(100);
	DECLARE @huso_horario   VARCHAR(20);
	DECLARE @longitud DECIMAL(9,6) = NULL; -- Declaro las variables que obtengo de la API
	DECLARE @latitud DECIMAL(9,6) = NULL;
	DECLARE @pais_espaniol NVARCHAR(100);

	DECLARE @rutaURL NVARCHAR(500) = 'https://geocoding-api.open-meteo.com/v1/search?' -- variables para la URL de la API
	DECLARE @countURL INT = 1;
	DECLARE @url NVARCHAR(500);
	DECLARE @Object INT;
	DECLARE @json TABLE(respuesta NVARCHAR(MAX));
	DECLARE @hr INT;
	DECLARE @estadoHttp INT;

	WHILE @Fila <= @UltimaFila -- Aca arranco a recorrer las filas del CSV
	BEGIN
		SELECT -- Le cargo a las variables los datos de esa fila en temp_sedes
			@idEstadio = TRIM(stadium_id),
			@nombre_estadio = NULLIF(TRIM(stadium_name), N''),
			@ciudad = NULLIF(TRIM(city_name), N''),
			@paisCsv = NULLIF(TRIM(country_name), N''),
			@capacidad = TRY_CONVERT(INT, NULLIF(TRIM(stadium_capacity), N'')) -- Basicamente con el NULLIF hago que se convierta en NULL si el campo estaba vacio en la tabla temporal
		FROM #TEMP_Sedes
		WHERE Fila = @Fila;

		BEGIN TRY -- Aca arranco con las validaciones, el try es para poder hacerle catch a los errores

			DELETE FROM @json; -- Vacio las variables para que en el siguiente registro esten limpias

			SET @latitud = NULL;
			SET @longitud = NULL;
			SET @zona_horaria = NULL;
			SET @pais_espaniol = NULL;
			SET @Object = NULL;

			IF @nombre_estadio IS NULL OR LEN(@nombre_estadio) > 100 OR LEN(@nombre_estadio) > 400 OR @ciudad IS NULL OR len(@Ciudad) > 400 -- Verifico nombre de sedes y ciudades
				THROW 51103, 'Nombre de estadio o ciudad vacio o mayor a 400 caracteres', 1;
			IF @capacidad IS NULL OR @capacidad NOT BETWEEN 1 AND 200000 -- Verifico capacidad
                THROW 51104, 'Capacidad vacia, no numerica o fuera del rango de Sede_Alta.', 1;

			-- Genero la url para la API
			SET @url = CONCAT(@rutaURL, 'name=', @ciudad, ',', @paisCsv, '&language=es', '&count=', 1)

			-- Llamo a la API
			EXEC @hr = sys.sp_OACreate 'MSXML2.ServerXMLHTTP.6.0', @Object OUTPUT;
			IF @hr <> 0 
				THROW 51110, N'No se pudo crear el objeto HTTP.', 1;

			EXEC @hr = sys.sp_OAMethod @Object, 'OPEN', NULL, 'GET', @url, 'FALSE'
			IF @hr <> 0
				THROW 51111, N'No se pudo abrir la solicitud a Open-Meteo.', 1;

			EXEC @hr = sys.sp_OAMethod @Object, 'SEND'
			IF @hr <> 0
				THROW 51112, N'No se pudo enviar la solicitud a Open-Meteo.', 1;
			
			-- Verifico el estado HTTP del llamado a la API Open-Meteo
			SET @estadoHttp = NULL;
			EXEC @hr = sys.sp_OAGetProperty @Object, 'STATUS', @estadoHttp OUTPUT;
			IF @hr <> 0
				THROW 51113, N'No se pudo leer el estado HTTP de Open-Meteo.', 1;

			IF ISNULL(@estadoHttp, 0) <> 200
			BEGIN
				SET @mensaje = CONCAT(N'Open-Meteo devolvió HTTP ', @estadoHttp);
				THROW 51114, @mensaje, 1;
			END;

			-- Guardo lo de la API en @json
			INSERT @json
				EXEC sp_OAGetProperty @Object, 'RESPONSETEXT'

			EXEC sys.sp_OADestroy @Object; -- Libero el objeto despues de usarlo y le asigno NULL como valor por las dudas
			SET @Object = NULL;

			SELECT -- De @json saco la latitud, la longitud, el pais en espaniol y la zona horaria y las asigno a las variables que cree antes
				@longitud = Resultados.res_longitud,
				@latitud = Resultados.res_latitud,
				@zona_horaria = Resultados.res_zona_horaria,
				@pais_espaniol = Resultados.res_nombre
			FROM @json AS j
			CROSS APPLY OPENJSON(j.respuesta, '$.results')
			WITH(
				res_latitud NVARCHAR(100) '$.latitude',
				res_longitud NVARCHAR(100) '$.longitude',
				res_zona_horaria NVARCHAR(100) '$.timezone',
				res_nombre NVARCHAR(100) '$.country'
			) AS Resultados

			-- Aca transformo las zonas horarias en IANA que me devolvio la API a Windows
			SET @zona_horaria_windows = CASE
				WHEN @zona_horaria LIKE 'America/Argentina/%'
				  OR @zona_horaria IN ('America/Buenos_Aires', 'America/Cordoba',
									   'America/Mendoza', 'America/Rosario')
					THEN 'Argentina Standard Time'

				WHEN @zona_horaria IN ('America/Los_Angeles', 'America/Vancouver')
					THEN 'Pacific Standard Time'
				WHEN @zona_horaria IN ('America/Denver', 'America/Edmonton')
					THEN 'Mountain Standard Time'
				WHEN @zona_horaria IN ('America/Chicago', 'America/Winnipeg')
					THEN 'Central Standard Time'
				WHEN @zona_horaria IN ('America/New_York', 'America/Toronto',
									   'America/Detroit', 'America/Montreal')
					THEN 'Eastern Standard Time'
				WHEN @zona_horaria IN ('America/Indianapolis', 'America/Indiana/Indianapolis')
					THEN 'US Eastern Standard Time'
				WHEN @zona_horaria IN ('America/Moncton', 'America/Halifax')
					THEN 'Atlantic Standard Time'
				WHEN @zona_horaria IN ('America/Mexico_City', 'America/Monterrey',
									   'America/Bahia_Banderas')
					THEN 'Central Standard Time (Mexico)'

				WHEN @zona_horaria = 'America/Sao_Paulo'  THEN 'E. South America Standard Time'
				WHEN @zona_horaria = 'America/Cuiaba'    THEN 'Central Brazilian Standard Time'
				WHEN @zona_horaria = 'America/Manaus'    THEN 'SA Western Standard Time'
				WHEN @zona_horaria = 'America/Bahia'     THEN 'Bahia Standard Time'
				WHEN @zona_horaria IN ('America/Fortaleza', 'America/Recife')
					THEN 'SA Eastern Standard Time'
				WHEN @zona_horaria = 'America/Santiago'   THEN 'Pacific SA Standard Time'
				WHEN @zona_horaria = 'America/Montevideo' THEN 'Montevideo Standard Time'

				WHEN @zona_horaria = 'Europe/London' THEN 'GMT Standard Time'
				WHEN @zona_horaria IN ('Europe/Paris', 'Europe/Madrid')
					THEN 'Romance Standard Time'
				WHEN @zona_horaria IN ('Europe/Berlin', 'Europe/Rome', 'Europe/Stockholm', 'Europe/Zurich')
					THEN 'W. Europe Standard Time'
				WHEN @zona_horaria = 'Europe/Kaliningrad' THEN 'Kaliningrad Standard Time'
				WHEN @zona_horaria = 'Europe/Moscow'      THEN 'Russian Standard Time'
				WHEN @zona_horaria = 'Europe/Samara'      THEN 'Russia Time Zone 3'
				WHEN @zona_horaria = 'Europe/Volgograd'   THEN 'Volgograd Standard Time'
				WHEN @zona_horaria = 'Asia/Yekaterinburg' THEN 'Ekaterinburg Standard Time'
				WHEN @zona_horaria = 'Asia/Shanghai'     THEN 'China Standard Time'
				WHEN @zona_horaria = 'Asia/Tokyo'        THEN 'Tokyo Standard Time'
				WHEN @zona_horaria = 'Asia/Seoul'        THEN 'Korea Standard Time'
				WHEN @zona_horaria = 'Asia/Qatar'        THEN 'Arab Standard Time'
				WHEN @zona_horaria = 'Africa/Johannesburg' THEN 'South Africa Standard Time'
			END;

			IF @zona_horaria_windows IS NULL
			   OR NOT EXISTS (
				   SELECT 1 FROM sys.time_zone_info WHERE name = @zona_horaria_windows
			   )
			BEGIN
				SET @mensaje = CONCAT(N'Zona IANA sin equivalencia disponible: ', @zona_horaria); -- Si no encuentra una equivalencia a esa zona IANA larga una excepcion
				THROW 51106, @mensaje, 1;
			END;

			SET @id_pais = ( -- Aca cargo el id del pais
				SELECT p.id_pais
				FROM Mundial.Pais AS p
				WHERE p.nombre = @pais_espaniol
			);

			IF @id_pais IS NULL
				THROW 51105, N'El país del CSV no está cargado en Mundial.Pais.', 1;

			SET @huso_horario = 'UTC' + DATENAME( -- Aca le cargo a huso horario el UTC (sin las letras UTC, hay que ver si hacen falta)
				TZOFFSET,
				CAST('2026-06-11T12:00:00' AS DATETIME2)
					AT TIME ZONE @zona_horaria_windows
			);

			SET @id_sede = ( -- Obtengo el id de esa sede
				SELECT s.id_sede
				FROM Mundial.Sede AS s
				WHERE s.nombre_estadio = @nombre_estadio
				  AND s.ciudad = @ciudad
				  AND s.id_pais = @id_pais
			);

			IF @id_sede IS NULL -- Si no existia la sede la agrego
			BEGIN
				EXEC Mundial.Sede_Alta
					@nombre_estadio, @ciudad, @id_pais, @capacidad,
					@huso_horario, @latitud, @longitud;
			END
			ELSE
			BEGIN -- Si existia la modifico
				EXEC Mundial.Sede_Modificar
					@id_sede, @nombre_estadio, @ciudad, @id_pais, @capacidad,
					@huso_horario, @latitud, @longitud;
			END;
		END TRY
		BEGIN CATCH
			PRINT CONCAT(N'Fila ', @Fila, N' (', @idEstadio, N'): ', ERROR_MESSAGE()); -- Con esto informo que fallo y por que
			IF @Object IS NOT NULL EXEC sys.sp_OADestroy @Object; -- Libero el objeto de la API si no llego al bloque que lo libera
		END CATCH
		SET @Fila += 1;
	END
END; 
GO
