/*
    Universidad Nacional de La Matanza
    Materia: 3641 - Bases de Datos Aplicada
    Grupo: 8
    Fecha: 10/11/2026
    Integrantes: Facundo David Iascas, Ramiro Javier De Rogatis, Gonzalo Daniel Cardozo, Thiago Dal Secco
    Descripcion: Testing del script ABMs/18_ABM_Idioma.sql (relacion 1:1)
*/

USE MundialDeFutbol;
GO
SET NOCOUNT ON;
GO

DELETE FROM Mundial.Idioma
WHERE idioma IN (N'IdiomaPrueba', N'IdiomaPruebaModificado');
GO

DECLARE @id_idioma INT;

EXEC Mundial.Idioma_Alta @idioma = N'IdiomaPrueba';
SELECT @id_idioma = id_idioma
FROM Mundial.Idioma
WHERE idioma = N'IdiomaPrueba';

EXEC Mundial.Idioma_Modificar
    @id_idioma = @id_idioma,
    @idioma = N'IdiomaPrueba',
    @idioma_nuevo = N'IdiomaPruebaModificado';
EXEC Mundial.Idioma_Baja
    @id_idioma = @id_idioma,
    @idioma = N'IdiomaPruebaModificado';

BEGIN TRY
    EXEC Mundial.Idioma_Alta @idioma = N'   ';
END TRY
BEGIN CATCH
    PRINT N'B1 (esperado: mensaje agrupado con 2 condiciones) -> ' + ERROR_MESSAGE();
END CATCH
GO
