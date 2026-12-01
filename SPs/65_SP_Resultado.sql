USE MundialDeFutbol
GO

CREATE OR ALTER PROCEDURE MfSPabm.Resultado_Alta
    @id_partido        INT,
    @empate            BIT,
    @id_pais_ganador   INT = NULL,
    @id_pais_perdedor  INT = NULL,
    @id_resultado      INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @errores NVARCHAR(2048) = N'';
    DECLARE @id_pais_local     INT;
    DECLARE @id_pais_visitante INT;

    -- 1) Partido
    IF @id_partido IS NULL
        SET @errores += N'id_partido es obligatorio. ';
    ELSE IF NOT EXISTS (SELECT 1 FROM Mundial.Partido WHERE id_partido = @id_partido)
        SET @errores += N'id_partido no existe en Mundial.Partido. ';
    ELSE IF EXISTS (SELECT 1 FROM Mundial.Resultado WHERE id_partido = @id_partido)
        SET @errores += N'El partido ya tiene un resultado cargado. ';

    -- 2) Empate
    IF @empate IS NULL
        SET @errores += N'empate es obligatorio (1 = empate, 0 = no empate). ';

    -- 3) Coherencia empate vs ganador/perdedor
    IF @empate = 1
    BEGIN
        IF @id_pais_ganador IS NOT NULL OR @id_pais_perdedor IS NOT NULL
            SET @errores += N'Si hay empate, no debe informarse ganador ni perdedor. ';
    END
    ELSE IF @empate = 0
    BEGIN
        IF @id_pais_ganador IS NULL
            SET @errores += N'Si no hay empate, id_pais_ganador es obligatorio. ';
        ELSE IF NOT EXISTS (SELECT 1 FROM Mundial.Pais WHERE id_pais = @id_pais_ganador)
            SET @errores += N'id_pais_ganador no existe en Mundial.Pais. ';

        IF @id_pais_perdedor IS NULL
            SET @errores += N'Si no hay empate, id_pais_perdedor es obligatorio. ';
        ELSE IF NOT EXISTS (SELECT 1 FROM Mundial.Pais WHERE id_pais = @id_pais_perdedor)
            SET @errores += N'id_pais_perdedor no existe en Mundial.Pais. ';

        IF @id_pais_ganador IS NOT NULL AND @id_pais_ganador = @id_pais_perdedor
            SET @errores += N'El ganador y el perdedor no pueden ser el mismo pais. ';
    END

    -- 4) Ganador y perdedor deben pertenecer al partido
    IF @id_partido IS NOT NULL AND @empate = 0
       AND @id_pais_ganador IS NOT NULL AND @id_pais_perdedor IS NOT NULL
    BEGIN
        SELECT @id_pais_local     = s_loc.id_pais,
               @id_pais_visitante = s_vis.id_pais
        FROM Mundial.Partido p
        INNER JOIN Mundial.Seleccion s_loc ON s_loc.id_seleccion = p.id_seleccion_local
        INNER JOIN Mundial.Seleccion s_vis ON s_vis.id_seleccion = p.id_seleccion_visitante
        WHERE p.id_partido = @id_partido;

        IF @id_pais_ganador NOT IN (@id_pais_local, @id_pais_visitante)
            SET @errores += N'id_pais_ganador no pertenece a las selecciones del partido. ';
        IF @id_pais_perdedor NOT IN (@id_pais_local, @id_pais_visitante)
            SET @errores += N'id_pais_perdedor no pertenece a las selecciones del partido. ';
    END

    IF @errores <> N''
        THROW 50601, @errores, 1;

    INSERT INTO Mundial.Resultado (id_partido, empate, id_pais_ganador, id_pais_perdedor)
    VALUES (@id_partido, @empate, @id_pais_ganador, @id_pais_perdedor);

    SET @id_resultado = CONVERT(INT, SCOPE_IDENTITY());
END;
GO


--Modificar
CREATE OR ALTER PROCEDURE MfSPabm.Resultado_Modificar
    @id_resultado      INT,
    @id_partido        INT,
    @empate            BIT,
    @id_pais_ganador   INT = NULL,
    @id_pais_perdedor  INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @errores NVARCHAR(2048) = N'';
    DECLARE @id_pais_local     INT;
    DECLARE @id_pais_visitante INT;

    -- 1) Resultado existe
    IF @id_resultado IS NULL
        SET @errores += N'id_resultado es obligatorio. ';
    ELSE IF NOT EXISTS (SELECT 1 FROM Mundial.Resultado WHERE id_resultado = @id_resultado)
        SET @errores += N'id_resultado no existe en Mundial.Resultado. ';

    -- 2) Partido
    IF @id_partido IS NULL
        SET @errores += N'id_partido es obligatorio. ';
    ELSE IF NOT EXISTS (SELECT 1 FROM Mundial.Partido WHERE id_partido = @id_partido)
        SET @errores += N'id_partido no existe en Mundial.Partido. ';
    ELSE IF EXISTS (
        SELECT 1 FROM Mundial.Resultado
        WHERE id_partido = @id_partido AND id_resultado <> @id_resultado
    )
        SET @errores += N'Otro resultado ya está asociado a ese partido. ';

    -- 3) Empate
    IF @empate IS NULL
        SET @errores += N'empate es obligatorio (1 = empate, 0 = no empate). ';

    -- 4) Coherencia
    IF @empate = 1
    BEGIN
        IF @id_pais_ganador IS NOT NULL OR @id_pais_perdedor IS NOT NULL
            SET @errores += N'Si hay empate, no debe informarse ganador ni perdedor. ';
    END
    ELSE IF @empate = 0
    BEGIN
        IF @id_pais_ganador IS NULL
            SET @errores += N'Si no hay empate, id_pais_ganador es obligatorio. ';
        ELSE IF NOT EXISTS (SELECT 1 FROM Mundial.Pais WHERE id_pais = @id_pais_ganador)
            SET @errores += N'id_pais_ganador no existe en Mundial.Pais. ';

        IF @id_pais_perdedor IS NULL
            SET @errores += N'Si no hay empate, id_pais_perdedor es obligatorio. ';
        ELSE IF NOT EXISTS (SELECT 1 FROM Mundial.Pais WHERE id_pais = @id_pais_perdedor)
            SET @errores += N'id_pais_perdedor no existe en Mundial.Pais. ';

        IF @id_pais_ganador IS NOT NULL AND @id_pais_ganador = @id_pais_perdedor
            SET @errores += N'El ganador y el perdedor no pueden ser el mismo pais. ';
    END

    -- 5) Ganador/perdedor pertenecen al partido
    IF @id_partido IS NOT NULL AND @empate = 0
       AND @id_pais_ganador IS NOT NULL AND @id_pais_perdedor IS NOT NULL
    BEGIN
        SELECT @id_pais_local     = s_loc.id_pais,
               @id_pais_visitante = s_vis.id_pais
        FROM Mundial.Partido p
        INNER JOIN Mundial.Seleccion s_loc ON s_loc.id_seleccion = p.id_seleccion_local
        INNER JOIN Mundial.Seleccion s_vis ON s_vis.id_seleccion = p.id_seleccion_visitante
        WHERE p.id_partido = @id_partido;

        IF @id_pais_ganador NOT IN (@id_pais_local, @id_pais_visitante)
            SET @errores += N'id_pais_ganador no pertenece a las selecciones del partido. ';
        IF @id_pais_perdedor NOT IN (@id_pais_local, @id_pais_visitante)
            SET @errores += N'id_pais_perdedor no pertenece a las selecciones del partido. ';
    END

    IF @errores <> N''
        THROW 50602, @errores, 1;

    UPDATE Mundial.Resultado
    SET id_partido       = @id_partido,
        empate           = @empate,
        id_pais_ganador  = @id_pais_ganador,
        id_pais_perdedor = @id_pais_perdedor
    WHERE id_resultado = @id_resultado;

    IF @@ERROR = 0 AND @@ROWCOUNT = 0
        THROW 50602, N'Los datos cambiaron durante la operación. Volvé a intentar. ', 1;
END;
GO


--Baja
CREATE OR ALTER PROCEDURE MfSPabm.Resultado_Baja
    @id_resultado INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @errores NVARCHAR(2048) = N'';

    IF @id_resultado IS NULL
        SET @errores += N'id_resultado es obligatorio. ';
    ELSE IF NOT EXISTS (SELECT 1 FROM Mundial.Resultado WHERE id_resultado = @id_resultado)
        SET @errores += N'id_resultado no existe en Mundial.Resultado. ';

    IF @errores <> N''
        THROW 50603, @errores, 1;

    DELETE FROM Mundial.Resultado WHERE id_resultado = @id_resultado;

    IF @@ERROR = 0 AND @@ROWCOUNT = 0
        THROW 50603, N'Los datos cambiaron durante la operación. Volvé a intentar. ', 1;
END;
GO
























