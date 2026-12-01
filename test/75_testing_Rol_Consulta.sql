/*
    Universidad Nacional de La Matanza
    Materia: 3641 - Bases de Datos Aplicada
    Grupo: 8
    Fecha: 30/11/2026
    Integrantes: Facundo David Iascas, Ramiro Javier De Rogatis, Gonzalo Daniel Cardozo, Thiago Dal Secco
    Descripcion: Testing de permisos del usuario usuarioConsulta (rol_consulta)
*/

USE MundialDeFutbol;
GO
SET NOCOUNT ON;
GO

EXECUTE AS USER = N'usuarioConsulta';
GO
PRINT N'Usuario: ' + USER_NAME();

SELECT prueba = N'CO1 Lee Mundial.Partido', cantidad = COUNT(*) FROM Mundial.Partido;

SELECT prueba = N'CO2 Lee Mundial.Gol', cantidad = COUNT(*) FROM Mundial.Gol;

SELECT prueba = N'CO3 Lee Mundial.Resultados', cantidad = COUNT(*) FROM Mundial.Resultados;

SELECT prueba = N'CO4 Lee Mundial.Pais', cantidad = COUNT(*) FROM Mundial.Pais;

SELECT prueba = N'CO5 Ejecuta el reporte de goleadores';
EXEC MfReportes.Goleadores_Torneo @top = 1;

BEGIN TRY
    SELECT TOP 1 id_jugador FROM Mundial.Jugador;
    PRINT N'CO6 Lee Mundial.Jugador (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CO6 Lee Mundial.Jugador (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    SELECT TOP 1 id_tecnico FROM Mundial.Tecnico;
    PRINT N'CO7 Lee Mundial.Tecnico (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CO7 Lee Mundial.Tecnico (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    SELECT TOP 1 id_arbitro FROM Mundial.Arbitro;
    PRINT N'CO8 Lee Mundial.Arbitro (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CO8 Lee Mundial.Arbitro (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    DELETE FROM Mundial.Gol WHERE 1 = 0;
    PRINT N'CO9 Borra directo en Mundial.Gol (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CO9 Borra directo en Mundial.Gol (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC Mundial.Gol_Alta @id_partido = -1, @id_jugador_autor = -1, @minuto = 1, @tipo = 'Jugada', @periodo = 'Primer tiempo';
    PRINT N'CO10 Ejecuta Gol_Alta (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CO10 Ejecuta Gol_Alta (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC MfSPabm.Resultado_Alta @id_partido = -1, @empate = 1;
    PRINT N'CO11 Ejecuta Resultado_Alta (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CO11 Ejecuta Resultado_Alta (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC MfSPabm.usp_Anunciante_Alta @nombre = N'Test', @id_pais_origen = -1;
    PRINT N'CO12 Ejecuta usp_Anunciante_Alta (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CO12 Ejecuta usp_Anunciante_Alta (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC MfSPabm.altaPais @nombrePais = NULL;
    PRINT N'CO13 Ejecuta altaPais (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CO13 Ejecuta altaPais (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

REVERT;
GO
