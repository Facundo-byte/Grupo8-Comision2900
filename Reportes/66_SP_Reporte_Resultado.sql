USE MundialDeFutbol
GO

--Reportes por todos los partidos
CREATE OR ALTER PROCEDURE MfReportes.Resultados_PorPartido
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        r.id_resultado,
        pa.id_partido,
        pa.fase,
        pa.fecha_hora_utc,
        -- Selección local y visitante
        p_loc.nombre                AS pais_local,
        p_vis.nombre                AS pais_visitante,
        -- Empate primero
        CASE WHEN r.empate = 1 THEN 'Sí' ELSE 'No' END AS empate,
        -- Ganador: NULL si empate
        CASE WHEN r.empate = 1 THEN NULL
             ELSE ISNULL(p_gan.nombre, 'Sin definir')
        END                         AS ganador,
        -- Perdedor: NULL si empate
        CASE WHEN r.empate = 1 THEN NULL
             ELSE ISNULL(p_per.nombre, 'Sin definir')
        END                         AS perdedor
    FROM Mundial.Resultado r
    INNER JOIN Mundial.Partido pa      ON pa.id_partido = r.id_partido
    INNER JOIN Mundial.Seleccion s_loc ON s_loc.id_seleccion = pa.id_seleccion_local
    INNER JOIN Mundial.Pais p_loc      ON p_loc.id_pais = s_loc.id_pais
    INNER JOIN Mundial.Seleccion s_vis ON s_vis.id_seleccion = pa.id_seleccion_visitante
    INNER JOIN Mundial.Pais p_vis      ON p_vis.id_pais = s_vis.id_pais
    LEFT JOIN Mundial.Pais p_gan       ON p_gan.id_pais = r.id_pais_ganador
    LEFT JOIN Mundial.Pais p_per       ON p_per.id_pais = r.id_pais_perdedor
    ORDER BY pa.fecha_hora_utc;
END;
GO

exec MfReportes.Resultados_PorPartido
go

--Reporte por fase
CREATE OR ALTER PROCEDURE MfReportes.Resultados_PorFase
    @fase VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    IF @fase IS NULL OR @fase NOT IN (
        'fasedegrupos','octavos de final','cuartos de final',
        'semifinal','tercer puesto','final'
    )
    BEGIN
        ;THROW 51501, N'fase invalida. ', 1;
    END

    SELECT
        r.id_resultado,
        pa.id_partido,
        pa.fase,
        pa.fecha_hora_utc,
        p_loc.nombre                AS pais_local,
        p_vis.nombre                AS pais_visitante,
        -- Empate primero
        CASE WHEN r.empate = 1 THEN 'Sí' ELSE 'No' END AS empate,
        -- Ganador: NULL si empate
        CASE WHEN r.empate = 1 THEN NULL
             ELSE ISNULL(p_gan.nombre, 'Sin definir')
        END                         AS ganador,
        -- Perdedor: NULL si empate
        CASE WHEN r.empate = 1 THEN NULL
             ELSE ISNULL(p_per.nombre, 'Sin definir')
        END                         AS perdedor
    FROM Mundial.Resultado r
    INNER JOIN Mundial.Partido pa      ON pa.id_partido = r.id_partido
    INNER JOIN Mundial.Seleccion s_loc ON s_loc.id_seleccion = pa.id_seleccion_local
    INNER JOIN Mundial.Pais p_loc      ON p_loc.id_pais = s_loc.id_pais
    INNER JOIN Mundial.Seleccion s_vis ON s_vis.id_seleccion = pa.id_seleccion_visitante
    INNER JOIN Mundial.Pais p_vis      ON p_vis.id_pais = s_vis.id_pais
    LEFT JOIN Mundial.Pais p_gan       ON p_gan.id_pais = r.id_pais_ganador
    LEFT JOIN Mundial.Pais p_per       ON p_per.id_pais = r.id_pais_perdedor
    WHERE pa.fase = @fase
    ORDER BY pa.fecha_hora_utc;
END;
GO

exec MfReportes.Resultados_PorFase 'fasedegrupos'
go

--Reporte por seleccion
CREATE OR ALTER PROCEDURE MfReportes.Resultados_PorSeleccion
    @id_seleccion INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @id_seleccion IS NULL OR NOT EXISTS (SELECT 1 FROM Mundial.Seleccion WHERE id_seleccion = @id_seleccion)
    BEGIN
        ;THROW 51502, N'id_seleccion invalido o inexistente. ', 1;
    END

    SELECT
        r.id_resultado,
        pa.id_partido,
        pa.fase,
        pa.fecha_hora_utc,
        p_loc.nombre                AS pais_local,
        p_vis.nombre                AS pais_visitante,
        CASE WHEN r.empate = 1 THEN 'Empate'
             ELSE ISNULL(p_gan.nombre, 'Sin definir')
        END                         AS ganador,
        CASE WHEN r.empate = 1 THEN NULL
             ELSE ISNULL(p_per.nombre, 'Sin definir')
        END                         AS perdedor,
        -- Resultado desde la perspectiva de la selección consultada
        CASE
            WHEN r.empate = 1 THEN 'Empate'
            WHEN s_loc.id_seleccion = @id_seleccion AND r.id_pais_ganador = p_loc.id_pais THEN 'Ganó'
            WHEN s_vis.id_seleccion = @id_seleccion AND r.id_pais_ganador = p_vis.id_pais THEN 'Ganó'
            ELSE 'Perdió'
        END                         AS resultado_para_la_seleccion
    FROM Mundial.Resultado r
    INNER JOIN Mundial.Partido pa      ON pa.id_partido = r.id_partido
    INNER JOIN Mundial.Seleccion s_loc ON s_loc.id_seleccion = pa.id_seleccion_local
    INNER JOIN Mundial.Pais p_loc      ON p_loc.id_pais = s_loc.id_pais
    INNER JOIN Mundial.Seleccion s_vis ON s_vis.id_seleccion = pa.id_seleccion_visitante
    INNER JOIN Mundial.Pais p_vis      ON p_vis.id_pais = s_vis.id_pais
    LEFT JOIN Mundial.Pais p_gan       ON p_gan.id_pais = r.id_pais_ganador
    LEFT JOIN Mundial.Pais p_per       ON p_per.id_pais = r.id_pais_perdedor
    WHERE s_loc.id_seleccion = @id_seleccion OR s_vis.id_seleccion = @id_seleccion
    ORDER BY pa.fecha_hora_utc;
END;
GO

exec MfReportes.Resultados_PorSeleccion @id_seleccion = 1
go



















