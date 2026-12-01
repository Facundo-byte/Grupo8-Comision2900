/*
    Universidad Nacional de La Matanza
    Materia: 3641 - Bases de Datos Aplicada
    Grupo: 8
    Fecha: 30/11/2026
    Integrantes: Facundo David Iascas, Ramiro Javier De Rogatis, Gonzalo Daniel Cardozo, Thiago Dal Secco
    Descripcion: Testing de permisos del usuario administrador (rol_administrador)
*/

USE MundialDeFutbol;
GO
SET NOCOUNT ON;
GO

EXECUTE AS USER = N'administrador';
GO
PRINT N'Usuario: ' + USER_NAME();

SELECT prueba = N'AD1 Lee Mundial.Jugador', cantidad = COUNT(*) FROM Mundial.Jugador;

SELECT prueba = N'AD2 Lee Mundial.Tecnico', cantidad = COUNT(*) FROM Mundial.Tecnico;

SELECT prueba = N'AD3 Lee Mundial.Arbitro', cantidad = COUNT(*) FROM Mundial.Arbitro;

BEGIN TRY
    EXEC Mundial.Gol_Alta @id_partido = -1, @id_jugador_autor = -1, @minuto = 1, @tipo = 'Jugada', @periodo = 'Primer tiempo';
END TRY
BEGIN CATCH
    PRINT N'AD4 Ejecuta Gol_Alta (esperado: llega al SP y rechaza los datos) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC MfSPabm.altaPais @nombrePais = NULL;
END TRY
BEGIN CATCH
    PRINT N'AD5 Ejecuta altaPais (esperado: llega al SP y rechaza los datos) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    EXEC MfReportes.Goleadores_Torneo @top = 1;
END TRY
BEGIN CATCH
    PRINT N'AD6 Ejecuta el reporte de goleadores (esperado: llega al SP y rechaza los datos) -> ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    CREATE TABLE Mundial.Test_Permisos (id INT);
    DROP TABLE Mundial.Test_Permisos;
    PRINT N'AD7 Crea y borra una tabla (esperado: permitido) -> OK';
END TRY
BEGIN CATCH
    PRINT N'AD7 Crea y borra una tabla (esperado: permitido) -> ' + ERROR_MESSAGE();
END CATCH

REVERT;
GO
