/*
    Universidad Nacional de La Matanza
    Materia: 3641 - Bases de Datos Aplicada
    Grupo: 8
    Fecha: 27/11/2026
    Integrantes: Facundo David Iascas, Ramiro Javier De Rogatis, Gonzalo Daniel Cardozo, Thiago Dal Secco
    Descripcion: Store procedure creado para el cambio de moneda
*/

USE MundialDeFutbol;
GO

CREATE OR ALTER PROCEDURE Mundial.CambiarMoneda
	@moneda_origen VARCHAR(20),
	@moneda_destino VARCHAR(20), 
	@tipo_cambio DECIMAL(19,10) OUTPUT, 
	@fecha DATE = NULL
AS
BEGIN
	SET NOCOUNT ON;

	SET @tipo_cambio = NULL;
	SET @moneda_origen = UPPER(TRIM(@moneda_origen)); -- Con el UPPER y el TRIM lo paso a mayusculas y le saco los espacios
    SET @moneda_destino = UPPER(TRIM(@moneda_destino));

	IF @moneda_origen IS NULL OR @moneda_destino IS NULL
       OR @moneda_origen NOT LIKE '[A-Z][A-Z][A-Z]'
       OR @moneda_destino NOT LIKE '[A-Z][A-Z][A-Z]'
        THROW 51201, N'Informá las monedas con códigos de tres letras.', 1;

	IF @moneda_origen = @moneda_destino
	BEGIN
		SET @tipo_cambio = 1; -- Si la moneda origen es igual a la destino me voy
		RETURN;
	END;

	DECLARE @url NVARCHAR(250) = CONCAT('https://api.frankfurter.dev/v2/rate/', @moneda_origen, '/', @moneda_destino);
	DECLARE @objeto INT;
	DECLARE @hr INT;
    DECLARE @estadoHttp INT; -- Todas las variables relacionadas a la API
    DECLARE @mensaje NVARCHAR(500);
    DECLARE @respuesta NVARCHAR(MAX);
    DECLARE @json TABLE (respuesta NVARCHAR(MAX));

	BEGIN TRY -- Arranco el TRY para poder manejar excepciones

		-- Hago el llamado a la API
		EXEC @hr = sys.sp_OACreate 'MSXML2.ServerXMLHTTP.6.0', @objeto OUTPUT;
        IF @hr <> 0
            THROW 51202, N'No se pudo crear el objeto HTTP.', 1;

        EXEC @hr = sys.sp_OAMethod @objeto, 'OPEN', NULL, 'GET', @url, 'FALSE';
        IF @hr <> 0
            THROW 51203, N'No se pudo abrir la consulta de cotización.', 1;

        EXEC @hr = sys.sp_OAMethod @objeto, 'SEND';
        IF @hr <> 0
            THROW 51204, N'No se pudo enviar la consulta de cotización.', 1;

        EXEC @hr = sys.sp_OAGetProperty @objeto, 'STATUS', @estadoHttp OUTPUT;
        IF @hr <> 0
            THROW 51205, N'No se pudo leer el estado HTTP.', 1;
		
		IF ISNULL(@estadoHttp, 0) <> 200 -- Si no me devolvio estado HTTP 200 
        BEGIN
            SET @mensaje = CONCAT(
                N'No se obtuvo la cotización ', @moneda_origen, N'/', @moneda_destino,
                N'. Estado HTTP: ', COALESCE(CONVERT(VARCHAR(10), @estadoHttp), 'sin estado')
            );
            THROW 51206, @mensaje, 1;
        END;

		-- Guardo el contenido de la API en @json (Basicamente la API me devuelve la conversion de la moneda origen a la destino)
		INSERT INTO @json (respuesta)
            EXEC @hr = sys.sp_OAGetProperty @objeto, 'RESPONSETEXT';
		
		IF @fecha IS NOT NULL
			SET @url += N'?date=' + CONVERT(NVARCHAR(10), @fecha, 23);

		EXEC sys.sp_OADestroy @objeto; -- Vacio el objeto que use x las dudas
        SET @objeto = NULL;

		-- Guardo la conversion que estaba en la tabla json en la variable respuesta, basicamente algo asi: {"base":"EUR","quote":"USD","rate":1.08}
		SET @respuesta = (SELECT TOP (1) respuesta FROM @json);

        IF ISNULL(ISJSON(@respuesta), 0) <> 1
            THROW 51208, N'La respuesta de cotización no es un JSON válido.', 1;

		-- Convierto el valor que estaba en texto de la conversion a decimal
        SET @tipo_cambio = TRY_CONVERT(DECIMAL(19,10), JSON_VALUE(@respuesta, '$.rate'));
        IF @tipo_cambio IS NULL OR @tipo_cambio <= 0
            THROW 51209, N'La API no devolvió una cotización válida.', 1;
    END TRY
    BEGIN CATCH
        IF @objeto IS NOT NULL
            EXEC sys.sp_OADestroy @objeto;
        THROW;
    END CATCH;
END;
GO