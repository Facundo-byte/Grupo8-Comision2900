/*
    Universidad Nacional de La Matanza
    Materia: 3641 - Bases de Datos Aplicada
    Grupo: 8
    Fecha: 27/11/2026
    Integrantes: Facundo David Iascas, Ramiro Javier De Rogatis, Gonzalo Daniel Cardozo, Thiago Dal Secco
    Descripcion: Test de Reporte de publicidad
*/
USE MundialDeFutbol
GO

--Inserto datos en Anunciante
INSERT INTO Mundial.Anunciante (nombre, id_pais_origen) VALUES 
('Maracuya', (select id_pais from Mundial.Pais where nombre = 'Brasil'));

select * from Mundial.Anunciante
go


--Inserto Campania
INSERT INTO Mundial.Campania (id_anunciante, nombre, fecha_desde, fecha_hasta) VALUES 
(7, 'Maracuya Mundial 2026', '2026-01-01', '2026-12-31');

select * from Mundial.Campania
go

select * from Mundial.Idioma
go

--Creo las piezas
INSERT INTO Mundial.Pieza_publicitaria (id_campania, titulo, id_idioma) VALUES 
(8, 'Maracuya bonito', 2);

select * from Mundial.Pieza_publicitaria
go

-- Insertamos los anuncios que se vieron EN LOS PARTIDOS
-- Partido 1 (Argentina vs Francia): Se alquilaron 4 espacios.
-- id_espacio 1, 2 y 3 pertenecen a la Sede 1.
INSERT INTO Mundial.Anuncios_en_Partido (id_partido, id_espacio, id_franja, id_pieza_publicitaria, id_sede, importe_aplicado, moneda_aplicada)
VALUES 
(3, 13, 1, 8, 4,50000.00, 'USD'); -- Espacio 4 -> Pritty

select * from Mundial.Sede
go


exec MfReportes.Ocupacion_Publicitaria_PorPartido
go








