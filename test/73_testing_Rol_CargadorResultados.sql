/*
    Universidad Nacional de La Matanza
    Materia: 3641 - Bases de Datos Aplicada
    Grupo: 8
    Fecha: 30/11/2026
    Integrantes: Facundo David Iascas, Ramiro Javier De Rogatis, Gonzalo Daniel Cardozo, Thiago Dal Secco
    Descripcion: Testing de permisos del usuario cargadorDeResultados (rol_cargador_resultados)
*/

USE MundialDeFutbol;
GO
SET NOCOUNT ON;
GO

EXECUTE AS USER = N'cargadorDeResultados';
GO
PRINT N'Usuario: ' + USER_NAME();

SELECT prueba = N'CR1 Lee Mundial.Partido', cantidad = COUNT(*) FROM Mundial.Partido;

SELECT prueba = N'CR2 Lee Mundial.Gol', cantidad = COUNT(*) FROM Mundial.Gol;

SELECT prueba = N'CR3 Lee Mundial.Resultados', cantidad = COUNT(*) FROM Mundial.Resultados;

BEGIN TRY
    EXEC Mundial.Gol_Alta @id_partido = -1, @id_jugador_autor = -1, @minuto = 1, @tipo = 'Jugada', @periodo = 'Primer tiempo';
END TRY
BEGIN CATCH
    PRINT N'CR4 Ejecuta Gol_Alta (esperado: llega al SP y rechaza los datos) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC MfSPabm.Tarjeta_Alta @id_partido = -1, @id_jugador = -1, @minuto = 1, @color = 'Roja';
END TRY
BEGIN CATCH
    PRINT N'CR5 Ejecuta Tarjeta_Alta (esperado: llega al SP y rechaza los datos) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC Mundial.Sustitucion_Alta @id_partido = -1, @id_seleccion = -1, @id_jugador_sale = -1, @id_jugador_entra = -2, @motivo = 'Tactica', @minuto = 1;
END TRY
BEGIN CATCH
    PRINT N'CR6 Ejecuta Sustitucion_Alta (esperado: llega al SP y rechaza los datos) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    SELECT TOP 1 id_jugador FROM Mundial.Jugador;
    PRINT N'CR7 Lee Mundial.Jugador (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CR7 Lee Mundial.Jugador (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    SELECT TOP 1 id_arbitro FROM Mundial.Arbitro;
    PRINT N'CR8 Lee Mundial.Arbitro (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CR8 Lee Mundial.Arbitro (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    DELETE FROM Mundial.Gol WHERE 1 = 0;
    PRINT N'CR9 Borra directo en Mundial.Gol (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CR9 Borra directo en Mundial.Gol (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    DELETE FROM Mundial.Resultados WHERE 1 = 0;
    PRINT N'CR10 Borra directo en Mundial.Resultados (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CR10 Borra directo en Mundial.Resultados (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC MfSPabm.usp_Anunciante_Alta @nombre = N'Test', @id_pais_origen = -1;
    PRINT N'CR11 Ejecuta usp_Anunciante_Alta (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CR11 Ejecuta usp_Anunciante_Alta (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC MfSPabm.altaJugador @IDListaConvocados = -1, @Nombre = 'Test', @Apellido = 'Test', @Dorsal = 1, @Club = 'Test';
    PRINT N'CR12 Ejecuta altaJugador (esperado: permiso denegado) -> SIN ERROR, el rol tiene permisos de mas';
END TRY
BEGIN CATCH
    PRINT N'CR12 Ejecuta altaJugador (esperado: permiso denegado) -> ' + ERROR_MESSAGE();
END CATCH

GO

-- carga de un resultado real, se borra al final
DECLARE @id_partido INT;
SELECT TOP 1 @id_partido = p.id_partido
FROM Mundial.Partido p
WHERE NOT EXISTS (SELECT 1 FROM Mundial.Resultados r WHERE r.id_partido = p.id_partido)
ORDER BY p.id_partido;

EXEC MfSPabm.Resultado_Alta @id_partido = @id_partido, @empate = 1;
SELECT prueba = N'CR13 Carga un resultado', id_resultado, id_partido, empate FROM Mundial.Resultados WHERE id_partido = @id_partido;

REVERT;
DELETE FROM Mundial.Resultados WHERE id_partido = @id_partido;
GO
