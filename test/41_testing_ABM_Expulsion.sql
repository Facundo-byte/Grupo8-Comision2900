/*
    Universidad Nacional de La Matanza
    Materia: 3641 - Bases de Datos Aplicada
    Grupo: 8
    Fecha: 10/11/2026
    Integrantes: Facundo David Iascas, Ramiro Javier De Rogatis, Gonzalo Daniel Cardozo, Thiago Dal Secco
    Descripcion: Testing del script ABMs/11_ABM_Expulsion.sql (relacion 1:1)
*/

USE MundialDeFutbol;
GO
SET NOCOUNT ON;

PRINT '=== TESTING ABM EXPULSION ===';

DECLARE @idPart INT = (
    SELECT TOP 1 p.id_partido
    FROM Mundial.Partido p
    WHERE EXISTS (
        SELECT 1
        FROM Mundial.Jugador j
        JOIN Mundial.ListaConvocados lc ON lc.id_lista = j.id_lista_convocados
        WHERE lc.id_seleccion IN (p.id_seleccion_local, p.id_seleccion_visitante)
    )
    ORDER BY p.id_partido
);
DECLARE @idJug INT = (
    SELECT TOP 1 j.id_jugador
    FROM Mundial.Jugador j
    JOIN Mundial.ListaConvocados lc ON lc.id_lista = j.id_lista_convocados
    JOIN Mundial.Partido p ON p.id_partido = @idPart
    WHERE lc.id_seleccion IN (p.id_seleccion_local, p.id_seleccion_visitante)
    ORDER BY j.id_jugador
);
DECLARE @tAmarilla1 INT, @tAmarilla2 INT, @tRoja INT, @idExp1 INT, @idExp2 INT;

IF @idPart IS NULL OR @idJug IS NULL
    PRINT 'FALTAN DATOS: se requieren partidos y jugadores.';
ELSE
BEGIN
    -- Preparar tarjetas de prueba
    EXEC MfSPabm.Tarjeta_Alta @idPart, @idJug, 15, 'Primera amarilla', 'Amarilla', @tAmarilla1 OUTPUT;
    EXEC MfSPabm.Tarjeta_Alta @idPart, @idJug, 65, 'Segunda amarilla', 'Amarilla', @tAmarilla2 OUTPUT;
    EXEC MfSPabm.Tarjeta_Alta @idPart, @idJug, 80, 'Roja directa', 'Roja', @tRoja OUTPUT;

    -- Caso 1: Doble amarilla sin amarilla previa (debe fallar con @tAmarilla1)
    BEGIN TRY
        EXEC MfSPabm.Expulsion_Alta @id_tarjeta = @tAmarilla1, @tipoexpulsion = 'Doble amarilla';
    END TRY
    BEGIN CATCH
        PRINT 'EX1 Doble amarilla sin previa OK (error esperado): ' + ERROR_MESSAGE();
    END CATCH

    -- Caso 2: Doble amarilla valida (con @tAmarilla2)
    EXEC MfSPabm.Expulsion_Alta @id_tarjeta = @tAmarilla2, @tipoexpulsion = 'Doble amarilla', @id_expulsion = @idExp1 OUTPUT;
    SELECT prueba = 'EX2 Doble amarilla valida', id_expulsion = @idExp1, id_tarjeta, tipoexpulsion FROM Mundial.Expulsion WHERE id_expulsion = @idExp1;

    -- Caso 3: Roja directa valida
    EXEC MfSPabm.Expulsion_Alta @id_tarjeta = @tRoja, @tipoexpulsion = 'Roja', @id_expulsion = @idExp2 OUTPUT;
    SELECT prueba = 'EX3 Roja directa valida', id_expulsion = @idExp2, id_tarjeta, tipoexpulsion FROM Mundial.Expulsion WHERE id_expulsion = @idExp2;

    -- Limpieza
    EXEC MfSPabm.Expulsion_Baja @id_expulsion = @idExp1;
    EXEC MfSPabm.Expulsion_Baja @id_expulsion = @idExp2;
    EXEC MfSPabm.Tarjeta_Baja @id_tarjeta = @tAmarilla1;
    EXEC MfSPabm.Tarjeta_Baja @id_tarjeta = @tAmarilla2;
    EXEC MfSPabm.Tarjeta_Baja @id_tarjeta = @tRoja;
END
GO
