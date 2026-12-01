USE MundialDeFutbol
GO

--Inserto datos en Anunciante
INSERT INTO Mundial.Anunciante (nombre, id_pais_origen) VALUES 
('Coca-Cola', 9), 
('Nike', 10), 
('Adidas', 11);

select * from Mundial.Anunciante
go

--Inserto Campania
INSERT INTO Mundial.Campania (id_anunciante, nombre, fecha_desde, fecha_hasta) VALUES 
(3, 'Coca-Cola Mundial 2026', '2026-01-01', '2026-12-31'),
(4, 'Nike Just Do It', '2026-01-01', '2026-12-31'),
(5, 'Adidas Football', '2026-01-01', '2026-12-31');

select * from Mundial.Campania
go

--Inserto una franja
INSERT INTO Mundial.Franja_publicitaria (nombre, tarifa_por_espacio, moneda) VALUES 
('Prime Time', 50000.00, 'USD');

--Creo las piezas
INSERT INTO Mundial.Pieza_publicitaria (id_campania, titulo, id_idioma) VALUES 
(4, 'Spot Coca-Cola', 1), 
(5, 'Comercial Nike', 1), 
(6, 'Adidas Balón', 1);

select * from Mundial.Espacio_publicitario
go

-- Insertamos los anuncios que se vieron EN LOS PARTIDOS
-- Partido 1 (Argentina vs Francia): Se alquilaron 3 espacios.
-- id_espacio 1, 2 y 3 pertenecen a la Sede 1.
INSERT INTO Mundial.Anuncios_en_Partido (id_partido, id_espacio, id_franja, id_pieza_publicitaria, id_sede, importe_aplicado, moneda_aplicada)
VALUES 
(1, 3, 1, 6, 1,50000.00, 'USD'); -- Espacio 4 -> Pritty

-- Partido 2 (México vs Japón) en la misma sede: Se alquiló 1 solo espacio (el 1)
INSERT INTO Mundial.Anuncios_en_Partido (id_partido, id_espacio, id_franja, id_pieza_publicitaria, id_sede, importe_aplicado, moneda_aplicada)
VALUES 
(2, 1, 1, 4, 1, 45000.00, 'USD'); -- Coca-Cola con descuento
GO
delete Mundial.Anuncios_en_Partido
go

select * from Mundial.Pais
go
-- 3. Ejecutamos el reporte
EXEC MfReportes.Ocupacion_Publicitaria_PorPartido;
GO

















