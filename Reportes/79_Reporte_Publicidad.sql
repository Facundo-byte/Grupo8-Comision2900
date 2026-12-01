USE MundialDeFutbol
GO

CREATE OR ALTER PROCEDURE MfReportes.Ocupacion_Publicitaria_PorPartido
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        pa.id_partido,
        pa.fecha_hora_utc,
        p_loc.nombre AS pais_local,
        p_vis.nombre AS pais_visitante,
        s.nombre_estadio AS sede,
        
        -- ESPACIO 1
        MAX(CASE WHEN ep.numero_espacio = 1 THEN a.nombre ELSE '-' END) AS esp_1_anunciante,
        MAX(CASE WHEN ep.numero_espacio = 1 THEN ap.importe_aplicado ELSE 0 END) AS esp_1_ingreso,

        -- ESPACIO 2
        MAX(CASE WHEN ep.numero_espacio = 2 THEN a.nombre ELSE '-' END) AS esp_2_anunciante,
        MAX(CASE WHEN ep.numero_espacio = 2 THEN ap.importe_aplicado ELSE 0 END) AS esp_2_ingreso,

        -- ESPACIO 3
        MAX(CASE WHEN ep.numero_espacio = 3 THEN a.nombre ELSE '-' END) AS esp_3_anunciante,
        MAX(CASE WHEN ep.numero_espacio = 3 THEN ap.importe_aplicado ELSE 0 END) AS esp_3_ingreso,

        -- ESPACIO 4
        MAX(CASE WHEN ep.numero_espacio = 4 THEN a.nombre ELSE '-' END) AS esp_4_anunciante,
        MAX(CASE WHEN ep.numero_espacio = 4 THEN ap.importe_aplicado ELSE 0 END) AS esp_4_ingreso,

        -- TOTALES DEL PARTIDO
        COUNT(ap.id_pieza_publicitaria) AS espacios_ocupados,
        ISNULL(SUM(ap.importe_aplicado), 0) AS ingreso_total

    FROM Mundial.Partido pa
    INNER JOIN Mundial.Sede s          ON s.id_sede = pa.id_sede
    INNER JOIN Mundial.Seleccion s_loc ON s_loc.id_seleccion = pa.id_seleccion_local
    INNER JOIN Mundial.Pais p_loc      ON p_loc.id_pais = s_loc.id_pais
    INNER JOIN Mundial.Seleccion s_vis ON s_vis.id_seleccion = pa.id_seleccion_visitante
    INNER JOIN Mundial.Pais p_vis      ON p_vis.id_pais = s_vis.id_pais
    
    -- Unimos con la tabla transaccional
    LEFT JOIN Mundial.Anuncios_en_Partido ap ON ap.id_partido = pa.id_partido
    -- AQUÍ ESTÁ LA CORRECCIÓN: cambié ep.id por ep.id_espacio (o como se llame tu PK)
    LEFT JOIN Mundial.Espacio_publicitario ep ON ep.id_espacio = ap.id_espacio AND ep.id_sede = s.id_sede
    LEFT JOIN Mundial.Pieza_publicitaria pie  ON pie.id_pieza = ap.id_pieza_publicitaria
    LEFT JOIN Mundial.Campania c              ON c.id_campania = pie.id_campania
    LEFT JOIN Mundial.Anunciante a            ON a.id_anunciante = c.id_anunciante
    
    GROUP BY 
        pa.id_partido, 
        pa.fecha_hora_utc, 
        p_loc.nombre, 
        p_vis.nombre, 
        s.nombre_estadio
    ORDER BY 
        pa.fecha_hora_utc, 
        pa.id_partido;
END;
GO












