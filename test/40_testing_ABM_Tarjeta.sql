/*
    Universidad Nacional de La Matanza
    Materia: 3641 - Bases de Datos Aplicada
    Grupo: 8
    Fecha: 10/11/2026
    Integrantes: Facundo David Iascas, Ramiro Javier De Rogatis, Gonzalo Daniel Cardozo, Thiago Dal Secco
    Descripcion: Testing del script ABMs/10_ABM_Tarjeta.sql (relacion 1:1)
*/

USE MundialDeFutbol;
GO
SET NOCOUNT ON;

PRINT '=== TESTING ABM TARJETA ===';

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
DECLARE @idTar INT;

IF @idPart IS NULL OR @idJug IS NULL
    PRINT 'FALTAN DATOS: se requieren partidos y jugadores.';
ELSE
BEGIN
    -- Caso 1: Alta valida
    EXEC MfSPabm.Tarjeta_Alta
        @id_partido = @idPart,
        @id_jugador = @idJug,
        @minuto = 35,
        @motivo = 'Falta tactica',
        @color = 'Amarilla',
        @id_tarjeta = @idTar OUTPUT;

    SELECT prueba = 'T1 Alta valida', id_tarjeta = @idTar, minuto, color, motivo FROM Mundial.Tarjeta WHERE id_tarjeta = @idTar;

    -- Caso 2: Color invalido (debe fallar)
    BEGIN TRY
        EXEC MfSPabm.Tarjeta_Alta
            @id_partido = @idPart,
            @id_jugador = @idJug,
            @minuto = 50,
            @motivo = 'Test',
            @color = 'Azul';
    END TRY
    BEGIN CATCH
        PRINT 'T2 Color invalido OK (error esperado): ' + ERROR_MESSAGE();
    END CATCH

    -- Caso 3: Modificacion valida
    EXEC MfSPabm.Tarjeta_Modificar
        @id_tarjeta = @idTar,
        @id_partido = @idPart,
        @id_jugador = @idJug,
        @minuto = 36,
        @motivo = 'Juego brusco',
        @color = 'Amarilla';
    SELECT prueba = 'T3 Modificacion valida', id_tarjeta, minuto, motivo FROM Mundial.Tarjeta WHERE id_tarjeta = @idTar;

    -- Caso 4: Baja valida
    EXEC MfSPabm.Tarjeta_Baja @id_tarjeta = @idTar;
    SELECT prueba = 'T4 Baja valida (0 filas)', filas = COUNT(*) FROM Mundial.Tarjeta WHERE id_tarjeta = @idTar;
END
GO
