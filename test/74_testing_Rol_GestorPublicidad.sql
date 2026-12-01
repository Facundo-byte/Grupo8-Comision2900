/*
    Universidad Nacional de La Matanza
    Materia: 3641 - Bases de Datos Aplicada
    Grupo: 8
    Fecha: 30/11/2026
    Integrantes: Facundo David Iascas, Ramiro Javier De Rogatis, Gonzalo Daniel Cardozo, Thiago Dal Secco
    Descripcion: Testing de permisos del usuario gestorDePublicidad (rol_gestor_publicidad)
*/

USE MundialDeFutbol;
GO
SET NOCOUNT ON;
GO

DELETE FROM Mundial.Anunciante WHERE nombre = N'TestGestor';
GO

EXECUTE AS USER = N'gestorDePublicidad';
GO
PRINT N'Usuario: ' + USER_NAME();

SELECT prueba = N'GP1 Lee Mundial.Anunciante', cantidad = COUNT(*) FROM Mundial.Anunciante;

SELECT prueba = N'GP2 Lee Mundial.Partido', cantidad = COUNT(*) FROM Mundial.Partido;

-- alta y baja de un anunciante real
DECLARE @id_pais INT, @id_anunciante INT;
SELECT TOP 1 @id_pais = id_pais FROM Mundial.Pais ORDER BY id_pais;

EXEC MfSPabm.usp_Anunciante_Alta @nombre = N'TestGestor', @id_pais_origen = @id_pais;
SELECT @id_anunciante = id_anunciante FROM Mundial.Anunciante WHERE nombre = N'TestGestor';
SELECT prueba = N'GP3 Alta de anunciante', id_anunciante, nombre FROM Mundial.Anunciante WHERE id_anunciante = @id_anunciante;

EXEC MfSPabm.usp_Anunciante_Baja @id_anunciante = @id_anunciante;
SELECT prueba = N'GP4 Baja de anunciante', cantidad = COUNT(*) FROM Mundial.Anunciante WHERE nombre = N'TestGestor';
GO

BEGIN TRY
    EXEC MfSPabm.usp_Campania_Alta @id_anunciante = -1, @nombre = N'Test', @fecha_desde = '2026-06-01', @fecha_hasta = '2026-06-02';
END TRY
BEGIN CATCH
    PRINT N'GP5 Ejecuta usp_Campania_Alta (esperado: llega al SP y rechaza los datos) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    SELECT TOP 1 id_jugador FROM Mundial.Jugador;
    PRINT N'GP6 Lee Mundial.Jugador (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'GP6 Lee Mundial.Jugador (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    SELECT TOP 1 id_resultado FROM Mundial.Resultados;
    PRINT N'GP7 Lee Mundial.Resultados (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'GP7 Lee Mundial.Resultados (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    DELETE FROM Mundial.Anunciante WHERE 1 = 0;
    PRINT N'GP8 Borra directo en Mundial.Anunciante (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'GP8 Borra directo en Mundial.Anunciante (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC Mundial.Gol_Alta @id_partido = -1, @id_jugador_autor = -1, @minuto = 1, @tipo = 'Jugada', @periodo = 'Primer tiempo';
    PRINT N'GP9 Ejecuta Gol_Alta (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'GP9 Ejecuta Gol_Alta (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC MfSPabm.Resultado_Alta @id_partido = -1, @empate = 1;
    PRINT N'GP10 Ejecuta Resultado_Alta (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'GP10 Ejecuta Resultado_Alta (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC MfSPabm.altaJugador @IDListaConvocados = -1, @Nombre = 'Test', @Apellido = 'Test', @Dorsal = 1, @Club = 'Test';
    PRINT N'GP11 Ejecuta altaJugador (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'GP11 Ejecuta altaJugador (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC MfReportes.Goleadores_Torneo @top = 1;
    PRINT N'GP12 Ejecuta el reporte de goleadores (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'GP12 Ejecuta el reporte de goleadores (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

REVERT;
GO
