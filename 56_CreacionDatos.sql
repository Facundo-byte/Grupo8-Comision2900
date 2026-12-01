USE MundialDeFutbol;
GO
SET NOCOUNT ON;

/*
============================================================
Inserto Paises
============================================================ 
*/

DECLARE @Paises TABLE (fila INT IDENTITY(1,1) PRIMARY KEY, nombre NVARCHAR(60));
INSERT INTO @Paises (nombre) VALUES
    (N'Argentina'), (N'Brasil'), (N'Uruguay'), (N'Colombia'), (N'Ecuador'), (N'Paraguay'),
    (N'Chile'), (N'China'), (N'Francia'), (N'Alemania'), (N'España'), (N'Inglaterra'),
    (N'Portugal'), (N'Qatar'), (N'Rusia'), (N'Sudáfrica'), (N'Suecia'),
    (N'Países Bajos'), (N'Croacia'), (N'Italia'), (N'Bélgica'), (N'Polonia'), (N'Austria'),
    (N'Noruega'), (N'Suiza'), (N'Serbia'), (N'México'), (N'Estados Unidos'), (N'Canadá'),
    (N'Costa Rica'), (N'Marruecos'), (N'Senegal'), (N'Nigeria'), (N'Costa de Marfil'),
    (N'Egipto'), (N'Japón'), (N'Corea del Sur'), (N'Australia'), (N'Eslovenia'),
    (N'Camerún'), (N'Dinamarca'), (N'Nueva Zelanda');

DECLARE @filaPais INT = 1;
DECLARE @totalPaises INT = (SELECT COUNT(*) FROM @Paises);
DECLARE @nombrePais NVARCHAR(60);

WHILE @filaPais <= @totalPaises
BEGIN
    SELECT @nombrePais = nombre FROM @Paises WHERE fila = @filaPais;
    IF NOT EXISTS (SELECT 1 FROM Mundial.Pais WHERE nombre = @nombrePais)
        EXEC MfSPabm.altaPais @nombrePais;
    SET @filaPais += 1;
END

--Insertado correctamente
select * from Mundial.Pais
order by id_pais
go



/* ============================================================
   CONFEDERACIONES (las 6 confederaciones continentales de la FIFA)
   Se insertan vía SP para respetar validaciones.
   ============================================================ */

DECLARE @Confederaciones TABLE (fila INT IDENTITY(1,1) PRIMARY KEY, nombre NVARCHAR(100), sigla VARCHAR(30));
INSERT INTO @Confederaciones (nombre, sigla) VALUES
    (N'Confederación Sudamericana de Fútbol', 'CONMEBOL'),
    (N'Unión de Asociaciones Europeas de Fútbol', 'UEFA'),
    (N'Confederación de Fútbol de Norte, Centroamérica y el Caribe', 'CONCACAF'),
    (N'Confederación Africana de Fútbol', 'CAF'),
    (N'Confederación Asiática de Fútbol', 'AFC'),
    (N'Confederación de Fútbol de Oceanía', 'OFC');

DECLARE @filaConfederacion INT = 1;
DECLARE @totalConfederaciones INT = (SELECT COUNT(*) FROM @Confederaciones);
DECLARE @nombreConfederacion NVARCHAR(100);
DECLARE @siglaConfederacion VARCHAR(30);

WHILE @filaConfederacion <= @totalConfederaciones
BEGIN
    SELECT @nombreConfederacion = nombre, @siglaConfederacion = sigla
    FROM @Confederaciones WHERE fila = @filaConfederacion;
    IF NOT EXISTS (SELECT 1 FROM Mundial.Confederacion WHERE sigla = @siglaConfederacion)
        EXEC MfSPabm.Confederacion_Alta @nombre = @nombreConfederacion, @sigla = @siglaConfederacion;
    SET @filaConfederacion += 1;
END
GO

--Insertado correctamente
select * from Mundial.confederacion
go

/* 
============================================================
      Grupos de 4 equipos, mezclando confederaciones.
============================================================ 
*/

DECLARE @Selecciones TABLE (
    fila INT IDENTITY(1,1) PRIMARY KEY,
    pais NVARCHAR(60),
    confederacion VARCHAR(30),
    grupo CHAR(1)
);
INSERT INTO @Selecciones (pais, confederacion, grupo) VALUES
    (N'Argentina', 'CONMEBOL', 'A'), (N'Francia', 'UEFA', 'A'),
    (N'México', 'CONCACAF', 'A'), (N'Japón', 'AFC', 'A'),
    (N'Brasil', 'CONMEBOL', 'B'), (N'España', 'UEFA', 'B'),
    (N'Estados Unidos', 'CONCACAF', 'B'), (N'Marruecos', 'CAF', 'B'),
    (N'Alemania', 'UEFA', 'C'), (N'Uruguay', 'CONMEBOL', 'C'),
    (N'Senegal', 'CAF', 'C'), (N'Corea del Sur', 'AFC', 'C'),
    (N'Inglaterra', 'UEFA', 'D'), (N'Colombia', 'CONMEBOL', 'D'),
    (N'Nigeria', 'CAF', 'D'), (N'Canadá', 'CONCACAF', 'D'),
    (N'Portugal', 'UEFA', 'E'), (N'Ecuador', 'CONMEBOL', 'E'),
    (N'Egipto', 'CAF', 'E'), (N'Costa Rica', 'CONCACAF', 'E'),
    (N'Italia', 'UEFA', 'F'), (N'Paraguay', 'CONMEBOL', 'F'),
    (N'Camerún', 'CAF', 'F'), (N'Australia', 'OFC', 'F'),
    (N'Países Bajos', 'UEFA', 'G'), (N'Bélgica', 'UEFA', 'G'),
    (N'Croacia', 'UEFA', 'G'), (N'Dinamarca', 'UEFA', 'G'),
    (N'Suiza', 'UEFA', 'H'), (N'Serbia', 'UEFA', 'H'),
    (N'Polonia', 'UEFA', 'H'), (N'Austria', 'UEFA', 'H');

<<<<<<< HEAD
select p.nombre from Mundial.Pais p

/* ---------------- GRUPO A ---------------- */
SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Argentina';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CONMEBOL', @Grupo = 'A';
=======
DECLARE @filaSeleccion INT = 1;
DECLARE @totalSelecciones INT = (SELECT COUNT(*) FROM @Selecciones);
DECLARE @paisSeleccion NVARCHAR(60);
DECLARE @confederacionSeleccion VARCHAR(30);
DECLARE @grupoSeleccion CHAR(1);
DECLARE @idPaisSeleccion INT;
>>>>>>> origin/main

WHILE @filaSeleccion <= @totalSelecciones
BEGIN
    SELECT
        @paisSeleccion = pais,
        @confederacionSeleccion = confederacion,
        @grupoSeleccion = grupo
    FROM @Selecciones WHERE fila = @filaSeleccion;

    SELECT @idPaisSeleccion = id_pais
    FROM Mundial.Pais WHERE nombre = @paisSeleccion;

    IF @idPaisSeleccion IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM Mundial.Seleccion WHERE id_pais = @idPaisSeleccion)
        EXEC MfSPabm.altaSeleccion
            @IDPais = @idPaisSeleccion,
            @Confederacion = @confederacionSeleccion,
            @Grupo = @grupoSeleccion;

<<<<<<< HEAD
/* ---------------- GRUPO B ---------------- */

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Brasil';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CONMEBOL', @Grupo = 'B';
go

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'España';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'B';
go

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'USA';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CONCACAF', @Grupo = 'B';
go

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Marruecos';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CAF', @Grupo = 'B';
go
/* ---------------- GRUPO C ---------------- */
SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Alemania';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'C';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Uruguay';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CONMEBOL', @Grupo = 'C';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Senegal';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CAF', @Grupo = 'C';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Corea del Sur';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'AFC', @Grupo = 'C';

/* ---------------- GRUPO D ---------------- */
SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Inglaterra';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'D';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Colombia';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CONMEBOL', @Grupo = 'D';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Nigeria';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CAF', @Grupo = 'D';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Canadá';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CONCACAF', @Grupo = 'D';

/* ---------------- GRUPO E ---------------- */
SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Portugal';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'E';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Ecuador';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CONMEBOL', @Grupo = 'E';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Egipto';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CAF', @Grupo = 'E';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Costa Rica';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CONCACAF', @Grupo = 'E';

/* ---------------- GRUPO F ---------------- */
SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Italia';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'F';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Paraguay';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CONMEBOL', @Grupo = 'F';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Costa de Marfil';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'CAF', @Grupo = 'F';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Australia';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'OFC', @Grupo = 'F';

/* ---------------- GRUPO G ---------------- */
SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Paises Bajos';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'G';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Bélgica';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'G';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Croacia';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'G';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Noruega';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'G';

/* ---------------- GRUPO H ---------------- */
DECLARE @idPais INT;
SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Suiza';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'H';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Serbia';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'H';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Polonia';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'H';

SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Austria';
EXEC MfSPabm.altaSeleccion @IDPais = @idPais, @Confederacion = 'UEFA', @Grupo = 'H';
=======
    SET @filaSeleccion += 1;
END
>>>>>>> origin/main
GO

--Todos los grupos tienen 4 selecciones cada uno
select grupo, count(*) as equipos_en_grupo from Mundial.Seleccion s
group by s.grupo
order by s.grupo
go

select * from Mundial.Seleccion
go

/* 
============================================================
   LISTAS DE CONVOCADOS (una por selección) - versión WHILE
============================================================ 
*/

DECLARE @idSeleccion INT;
DECLARE @minId       INT;
DECLARE @maxId       INT;
DECLARE @grupo       CHAR(1);
DECLARE @pais        VARCHAR(30);

SELECT @minId = MIN(id_seleccion), @maxId = MAX(id_seleccion)
FROM Mundial.Seleccion;

SET @idSeleccion = @minId;

WHILE @idSeleccion <= @maxId
BEGIN
    -- Solo procesamos si la selección existe (puede haber huecos por bajas)
    IF EXISTS (SELECT 1 FROM Mundial.Seleccion WHERE id_seleccion = @idSeleccion)
    BEGIN
        SELECT @grupo = s.grupo, @pais = p.nombre
        FROM Mundial.Seleccion s
        INNER JOIN Mundial.Pais p ON p.id_pais = s.id_pais
        WHERE s.id_seleccion = @idSeleccion;

        BEGIN TRY
            EXEC MfSPabm.altaListaConvocados @IDSeleccion = @idSeleccion;
        END TRY
        BEGIN CATCH
            PRINT '  (omitida: ya tenía lista o error de validación)';
        END CATCH
    END

    SET @idSeleccion = @idSeleccion + 1;
END
GO

--Cada seleccion tiene su lista
select * from Mundial.ListaConvocados
go


/*
============================================================
Creo los jugadores
============================================================
*/

USE MundialDeFutbol;
GO

/* ============================================================
   JUGADORES (4 por lista de convocados)
   ============================================================ */

-- 1) Armo la tabla de jugadores a insertar
DECLARE @Jugadores TABLE (
    fila            INT IDENTITY(1,1) PRIMARY KEY,
    nombrePais      VARCHAR(30),
    nombre          VARCHAR(50),
    apellido        VARCHAR(50),
    dorsal          INT,
    club            VARCHAR(50)
);

INSERT INTO @Jugadores (nombrePais, nombre, apellido, dorsal, club) VALUES
-- GRUPO A
('Argentina',    'Emiliano',  'Martínez',   23, 'Chelsea'),
('Argentina',    'Lionel',    'Messi',      10, 'Inter Miami'),
('Argentina',    'Julián',    'Álvarez',     9, 'Atlético Madrid'),
('Argentina',    'Enzo',      'Fernández',  24, 'Manchester City'),
('Francia',      'Mike',      'Maignan',    16, 'AC Milan'),
('Francia',      'Kylian',    'Mbappé',     10, 'Real Madrid'),
('Francia',      'Antoine',   'Griezmann',   7, 'Atlético Madrid'),
('Francia',      'Aurélien',  'Tchouaméni',  8, 'Real Madrid'),
('México',       'Guillermo', 'Ochoa',      13, 'América'),
('México',       'Hirving',   'Lozano',     22, 'PSV'),
('México',       'Santiago',  'Giménez',     9, 'Feyenoord'),
('México',       'Edson',     'Álvarez',     4, 'West Ham'),
('Japon',        'Takefusa',  'Kubo',       11, 'Real Sociedad'),
('Japon',        'Wataru',    'Endo',        6, 'Liverpool'),
('Japon',        'Kaoru',     'Mitoma',      9, 'Brighton'),
('Japon',        'Shuichi',   'Gonda',       1, 'Shimizu S-Pulse'),

-- GRUPO B
('Brasil',       'Alisson',   'Becker',      1, 'Liverpool'),
('Brasil',       'Vinícius',  'Júnior',      7, 'Real Madrid'),
('Brasil',       'Rodrygo',   'Goes',       11, 'Real Madrid'),
('Brasil',       'Casemiro',  'Santos',      5, 'Manchester United'),
('España',       'Unai',      'Simón',       1, 'Athletic Bilbao'),
('España',       'Pedri',     'González',    8, 'Barcelona'),
('España',       'Álvaro',    'Morata',      7, 'Atlético Madrid'),
('España',       'Rodri',     'Hernández',  16, 'Manchester City'),
('USA',          'Christian','Pulisic',    10, 'AC Milan'),
('USA',          'Weston',   'McKennie',    8, 'Juventus'),
('USA',          'Tyler',    'Adams',       4, 'Bournemouth'),
('USA',          'Matt',     'Turner',      1, 'Nottingham Forest'),
('Marruecos',    'Yassine',   'Bounou',      1, 'Al-Hilal'),
('Marruecos',    'Hakim',     'Ziyech',     10, 'Galatasaray'),
('Marruecos',    'Achraf',    'Hakimi',      2, 'PSG'),
('Marruecos',    'Sofyan',    'Amrabat',     4, 'Fenerbahçe'),

-- GRUPO C
('Alemania',     'Manuel',    'Neuer',       1, 'Bayern Múnich'),
('Alemania',     'Jamal',     'Musiala',    10, 'Bayern Múnich'),
('Alemania',     'Kai',       'Havertz',     7, 'Arsenal'),
('Alemania',     'Joshua',    'Kimmich',     6, 'Bayern Múnich'),
('Uruguay',      'Sergio',    'Rochet',      1, 'Nacional'),
('Uruguay',      'Federico',  'Valverde',    8, 'Real Madrid'),
('Uruguay',      'Darwin',    'Núñez',       9, 'Liverpool'),
('Uruguay',      'Ronald',    'Araújo',      4, 'Barcelona'),
('Senegal',      'Édouard',   'Mendy',      16, 'Al-Hilal'),
('Senegal',      'Sadio',     'Mané',       10, 'Al-Nassr'),
('Senegal',      'Kalidou',   'Koulibaly',   3, 'Al-Hilal'),
('Senegal',      'Idrissa',   'Gueye',       5, 'Everton'),
('Corea del Sur','Kim',       'Seung-gyu',   1, 'Al-Shabab'),
('Corea del Sur','Son',       'Heung-min',   7, 'Tottenham'),
('Corea del Sur','Lee',       'Kang-in',    18, 'PSG'),
('Corea del Sur','Kim',       'Min-jae',     4, 'Bayern Múnich'),

-- GRUPO D
('Inglaterra',   'Jordan',    'Pickford',    1, 'Everton'),
('Inglaterra',   'Jude',      'Bellingham', 10, 'Real Madrid'),
('Inglaterra',   'Harry',     'Kane',        9, 'Bayern Múnich'),
('Inglaterra',   'Bukayo',    'Saka',        7, 'Arsenal'),
('Colombia',     'David',     'Ospina',      1, 'Atlético Nacional'),
('Colombia',     'James',     'Rodríguez',  10, 'Rayo Vallecano'),
('Colombia',     'Luis',      'Díaz',        7, 'Liverpool'),
('Colombia',     'Jhon',      'Durán',       9, 'Aston Villa'),
('Nigeria',      'Francis',   'Uzoho',      23, 'Omonia'),
('Nigeria',      'Victor',    'Osimhen',     9, 'Napoli'),
('Nigeria',      'Ademola',   'Lookman',    11, 'Atalanta'),
('Nigeria',      'Alex',      'Iwobi',       8, 'Fulham'),
('Canadá',       'Milan',     'Borjan',      1, 'Slovan Bratislava'),
('Canadá',       'Alphonso',  'Davies',     19, 'Bayern Múnich'),
('Canadá',       'Jonathan',  'David',       9, 'Lille'),
('Canadá',       'Cyle',      'Larin',      17, 'Mallorca'),

-- GRUPO E
('Portugal',     'Diogo',     'Costa',       1, 'Porto'),
('Portugal',     'Cristiano', 'Ronaldo',     7, 'Al-Nassr'),
('Portugal',     'Bruno',     'Fernandes',   8, 'Manchester United'),
('Portugal',     'Bernardo',  'Silva',      10, 'Manchester City'),
('Ecuador',      'Hernán',    'Galíndez',    1, 'Liga de Quito'),
('Ecuador',      'Moisés',    'Caicedo',     8, 'Chelsea'),
('Ecuador',      'Enner',     'Valencia',   13, 'Internacional'),
('Ecuador',      'Piero',     'Hincapié',    3, 'Bayer Leverkusen'),
('Egipto',       'Mohamed',   'El-Shenawy',  1, 'Al Ahly'),
('Egipto',       'Mohamed',   'Salah',      10, 'Liverpool'),
('Egipto',       'Omar',      'Marmoush',    9, 'Manchester City'),
('Egipto',       'Mostafa',   'Mohamed',     5, 'Al Ahly'),
('Costa Rica',   'Keylor',    'Navas',       1, 'Newell''s Old Boys'),
('Costa Rica',   'Joel',      'Campbell',   12, 'Alajuelense'),
('Costa Rica',   'Manfred',   'Ugalde',      9, 'Spartak Moscú'),
('Costa Rica',   'Francisco', 'Calvo',       3, 'Konyaspor'),

-- GRUPO F
('Italia',       'Gianluigi', 'Donnarumma',  1, 'PSG'),
('Italia',       'Nicolò',    'Barella',     8, 'Inter'),
('Italia',       'Federico',  'Chiesa',     14, 'Liverpool'),
('Italia',       'Alessandro','Bastoni',     5, 'Inter'),
('Paraguay',     'Antonio',   'Sanabria',    1, 'Cerro Porteño'),
('Paraguay',     'Miguel',    'Almirón',    10, 'Atlanta United'),
('Paraguay',     'Ramón',     'Sosa',        8, 'Nottingham Forest'),
('Paraguay',     'Gustavo',   'Gómez',       3, 'Palmeiras'),
('Costa de Marfil',      'André',     'Onana',       1, 'Manchester United'),
('Costa de Marfil',      'Vincent',   'Aboubakar',   9, 'Beşiktaş'),
('Costa de Marfil',      'Karl',      'Toko Ekambi', 7, 'Abha'),
('Costa de Marfil',      'Frank',     'Zambo Anguissa', 8, 'Napoli'),
('Australia',    'Mathew',    'Ryan',        1, 'AZ Alkmaar'),
('Australia',    'Jackson',   'Irvine',      6, 'St. Pauli'),
('Australia',    'Mitchell',  'Duke',        9, 'Machida Zelvia'),
('Australia',    'Harry',     'Souttar',     5, 'Sheffield United'),

-- GRUPO G
('Paises Bajos', 'Bart',      'Verbruggen',  1, 'Brighton'),
('Paises Bajos', 'Virgil',    'van Dijk',    4, 'Liverpool'),
('Paises Bajos', 'Frenkie',   'de Jong',     8, 'Barcelona'),
('Paises Bajos', 'Cody',      'Gakpo',      11, 'Liverpool'),
('Bélgica',      'Koen',      'Casteels',    1, 'Al-Qadsiah'),
('Bélgica',      'Kevin',     'De Bruyne',   7, 'Napoli'),
('Bélgica',      'Romelu',    'Lukaku',      9, 'Napoli'),
('Bélgica',      'Jérémy',    'Doku',       11, 'Manchester City'),
('Croacia',      'Dominik',   'Livaković',   1, 'Fenerbahçe'),
('Croacia',      'Luka',      'Modrić',     10, 'AC Milan'),
('Croacia',      'Mateo',     'Kovačić',     8, 'Manchester City'),
('Croacia',      'Joško',     'Gvardiol',    4, 'Manchester City'),
('Noruega',    'Kasper',    'Schmeichel',  1, 'Anderlecht'),
('Noruega',    'Christian', 'Eriksen',    10, 'Wolfsburg'),
('Noruega',    'Rasmus',    'Højlund',     9, 'Napoli'),
('Noruega',    'Pierre-Emile','Højbjerg',  2, 'Marsella'),

-- GRUPO H
('Suiza',        'Yann',      'Sommer',      1, 'Inter'),
('Suiza',        'Granit',    'Xhaka',       8, 'Bayer Leverkusen'),
('Suiza',        'Manuel',    'Akanji',      5, 'Inter'),
('Suiza',        'Breel',     'Embolo',      9, 'Mónaco'),
('Serbia',       'Predrag',   'Rajković',    1, 'Mallorca'),
('Serbia',       'Dušan',     'Vlahović',    9, 'Juventus'),
('Serbia',       'Sergej',    'Milinković-Savić', 20, 'Al-Hilal'),
('Serbia',       'Aleksandar','Mitrović',   10, 'Al-Hilal'),
('Polonia',      'Wojciech',  'Szczęsny',    1, 'Barcelona'),
('Polonia',      'Robert',    'Lewandowski', 9, 'Barcelona'),
('Polonia',      'Piotr',     'Zieliński',  10, 'Inter'),
('Polonia',      'Nicola',    'Zalewski',    5, 'Atalanta'),
('Austria',      'Patrick',   'Pentz',       1, 'Brøndby'),
('Austria',      'Marcel',    'Sabitzer',   10, 'Borussia Dortmund'),
('Austria',      'Konrad',    'Laimer',      8, 'Bayern Múnich'),
('Austria',      'Marko',     'Arnautović',  7, 'Estrella Roja');

-- 2) Recorro la tabla con WHILE (usando TOP 1 + id > @ultimo)
DECLARE @fila            INT = 0;
DECLARE @totalFilas      INT;
DECLARE @idLista         INT;
DECLARE @nombrePais      VARCHAR(30);
DECLARE @nombre          VARCHAR(50);
DECLARE @apellido        VARCHAR(50);
DECLARE @dorsal          INT;
DECLARE @club            VARCHAR(50);

SELECT @totalFilas = MAX(fila) FROM @Jugadores;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT
        @nombrePais = j.nombrePais,
        @nombre     = j.nombre,
        @apellido   = j.apellido,
        @dorsal     = j.dorsal,
        @club       = j.club
    FROM @Jugadores j
    WHERE j.fila = @fila;

    SET @idLista = NULL;
    -- Resuelvo la lista de convocados del país
    SELECT @idLista = lc.id_lista
    FROM Mundial.ListaConvocados lc
    JOIN Mundial.Seleccion s ON s.id_seleccion = lc.id_seleccion
    JOIN Mundial.Pais p      ON p.id_pais       = s.id_pais
    WHERE p.nombre = @nombrePais;

    BEGIN TRY
        EXEC MfSPabm.altaJugador
             @IDListaConvocados = @idLista,
             @Nombre            = @nombre,
             @Apellido          = @apellido,
             @Dorsal            = @dorsal,
             @Club              = @club;
    END TRY
    BEGIN CATCH
        PRINT '  (omitido: error de validación)';
    END CATCH
END
GO

--Jugadores insertados
select * from Mundial.Jugador
go

/*
============================================================
IDIOMAS 
============================================================ 
*/

DECLARE @Idiomas TABLE (
    fila   INT IDENTITY(1,1) PRIMARY KEY,
    idioma NVARCHAR(200)
);

INSERT INTO @Idiomas (idioma) VALUES
(N'Español'),
(N'Portugués'),
(N'Inglés'),
(N'Francés'),
(N'Alemán'),
(N'Italiano'),
(N'Polaco'),
(N'Árabe'),
(N'Persa'),
(N'Neerlandés');

DECLARE @fila       INT = 0;
DECLARE @totalFilas INT;
DECLARE @idioma     NVARCHAR(200);

SELECT @totalFilas = MAX(fila) FROM @Idiomas;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT @idioma = idioma FROM @Idiomas WHERE fila = @fila;
    BEGIN TRY
        EXEC Mundial.Idioma_Alta @idioma = @idioma;
        PRINT '  Insertado.';
    END TRY
    BEGIN CATCH
        PRINT '  (omitido: ' + ERROR_MESSAGE() + ')';
    END CATCH
END
GO

--Insertados correctamente
select * from Mundial.Idioma
go

/* 
============================================================
2) ÁRBITROS 
============================================================ 
*/

DECLARE @Arbitros TABLE (
    fila          INT IDENTITY(1,1) PRIMARY KEY,
    nombre        NVARCHAR(200),
    apellido      NVARCHAR(200),
    fecha_nac     DATE,
    nombrePais    VARCHAR(30),
    siglaConf     VARCHAR(50),
    categoria     NVARCHAR(50),
    habilitado    BIT,
    idioma        NVARCHAR(200)
);

INSERT INTO @Arbitros (nombre, apellido, fecha_nac, nombrePais, siglaConf, categoria, habilitado, idioma) VALUES
-- CONMEBOL
(N'Facundo',    N'Tello',     '1982-06-05', 'Argentina',    'CONMEBOL', N'FIFA', 1, N'Español'),
(N'Raphael',    N'Claus',     '1977-09-06', 'Brasil',       'CONMEBOL', N'FIFA', 1, N'Portugués'),
(N'Wilton',     N'Sampaio',   '1981-12-28', 'Brasil',       'CONMEBOL', N'FIFA', 1, N'Portugués'),

-- UEFA
(N'Clément',    N'Turpin',    '1982-05-16', 'Francia',      'UEFA',     N'FIFA', 1, N'Francés'),
(N'Anthony',    N'Taylor',    '1978-10-20', 'Inglaterra',   'UEFA',     N'FIFA', 1, N'Inglés'),
(N'Daniele',    N'Orsato',    '1975-11-23', 'Italia',       'UEFA',     N'FIFA', 1, N'Italiano'),
(N'Felix',      N'Brych',     '1975-08-03', 'Alemania',     'UEFA',     N'FIFA', 1, N'Alemán'),
(N'Michael',    N'Oliver',    '1985-02-20', 'Inglaterra',   'UEFA',     N'FIFA', 1, N'Inglés'),
(N'Szymon',     N'Marciniak', '1981-01-07', 'Polonia',      'UEFA',     N'FIFA', 1, N'Polaco'),

-- CONCACAF
(N'César',      N'Ramos',     '1983-12-05', 'México',       'CONCACAF', N'FIFA', 1, N'Español'),
(N'Ismail',     N'Elfath',    '1982-03-03', 'USA','CONCACAF', N'FIFA', 1, N'Inglés'),

-- CAF
(N'Victor',     N'Gomes',     '1976-12-30', 'Nigeria',      'CAF',      N'FIFA', 1, N'Inglés'),
(N'Mustapha',   N'Ghorbal',   '1985-09-19', 'Marruecos',    'CAF',      N'FIFA', 1, N'Árabe'),

-- AFC
(N'Alireza',    N'Faghani',   '1978-03-21', 'Australia',    'AFC',      N'FIFA', 1, N'Persa'),
(N'Abdulrahman',N'Al-Jassim', '1987-10-14', 'Australia',    'AFC',      N'FIFA', 1, N'Árabe'),

-- OFC
(N'Matthew',    N'Conger',    '1986-06-11', 'Nueva Zelanda','OFC',      N'FIFA', 1, N'Inglés');

DECLARE @fila         INT = 0;
DECLARE @totalFilas   INT;
DECLARE @nombre       NVARCHAR(200);
DECLARE @apellido     NVARCHAR(200);
DECLARE @fechaNac     DATE;
DECLARE @nombrePais   VARCHAR(30);
DECLARE @siglaConf    VARCHAR(50);
DECLARE @categoria    NVARCHAR(50);
DECLARE @habilitado   BIT;
DECLARE @idioma       NVARCHAR(200);
DECLARE @idPais       INT;
DECLARE @idConf       INT;
DECLARE @idIdioma     INT;

SELECT @totalFilas = MAX(fila) FROM @Arbitros;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT
        @nombre     = nombre,
        @apellido   = apellido,
        @fechaNac   = fecha_nac,
        @nombrePais = nombrePais,
        @siglaConf  = siglaConf,
        @categoria  = categoria,
        @habilitado = habilitado,
        @idioma     = idioma
    FROM @Arbitros
    WHERE fila = @fila;

    -- Resuelvo FKs
    SELECT @idPais   = id_pais          FROM Mundial.Pais         WHERE nombre = @nombrePais;
    SELECT @idConf   = id_confederacion FROM Mundial.Confederacion WHERE sigla  = @siglaConf;
    SELECT @idIdioma = id_idioma        FROM Mundial.Idioma        WHERE idioma = @idioma;

    BEGIN TRY
        EXEC MfSPabm.Arbitro_Alta
             @nombre           = @nombre,
             @apellido         = @apellido,
             @fecha_nacimiento = @fechaNac,
             @id_pais          = @idPais,
             @id_confederacion = @idConf,
             @categoria        = @categoria,
             @habilitado       = @habilitado,
             @id_idioma        = @idIdioma;
        PRINT '  Árbitro insertado.';
    END TRY
    BEGIN CATCH
        PRINT '  (omitido: ' + ERROR_MESSAGE() + ')';
    END CATCH
END
GO

--insertados correctamente
select * from Mundial.Arbitro
go

USE MundialDeFutbol;
GO

/* 
============================================================
   SEDES DEL MUNDIAL EN ARGENTINA 
============================================================
*/

-- 1) Resuelvo id_pais de Argentina
DECLARE @idPais INT;
SELECT @idPais = id_pais FROM Mundial.Pais WHERE nombre = 'Argentina';

IF @idPais IS NULL
BEGIN
    PRINT 'ERROR: no existe el país Argentina. Cargalo antes.';
    RETURN;
END

-- 2) Tabla variable con las sedes
DECLARE @Sedes TABLE (
    fila           INT IDENTITY(1,1) PRIMARY KEY,
    nombre_estadio NVARCHAR(400),
    ciudad         NVARCHAR(400),
    capacidad      INT,
    huso_horario   VARCHAR(20),
    latitud        DECIMAL(9,6),
    longitud       DECIMAL(9,6)
);

INSERT INTO @Sedes (nombre_estadio, ciudad, capacidad, huso_horario, latitud, longitud) VALUES
(N'Estadio Monumental Antonio V. Liberti', N'Buenos Aires',    84000, 'UTC-03:00', -34.545278, -58.449722),
(N'Estadio Alberto J. Armando (La Bombonera)', N'Buenos Aires', 54000, 'UTC-03:00', -34.635556, -58.364722),
(N'Estadio Ciudad de La Plata',            N'La Plata',         53000, 'UTC-03:00', -34.913611, -57.989167),
(N'Estadio Mario Alberto Kempes',          N'Córdoba',          57000, 'UTC-03:00', -31.368611, -64.246667),
(N'Estadio Malvinas Argentinas',           N'Mendoza',          40268, 'UTC-03:00', -32.889444, -68.879722),
(N'Estadio Gigante de Arroyito',           N'Rosario',          41954, 'UTC-03:00', -32.938333, -60.626667),
(N'Estadio Padre Ernesto Martearena',      N'Salta',            20408, 'UTC-03:00', -24.816389, -65.418333),
(N'Estadio Bicentenario de San Juan',      N'San Juan',         25000, 'UTC-03:00', -31.537500, -68.550000),
(N'Estadio Único de La Plata',             N'La Plata',         20000, 'UTC-03:00', -34.916667, -57.983333),
(N'Estadio José Amalfitani',               N'Buenos Aires',     49540, 'UTC-03:00', -34.636389, -58.526111),
(N'Estadio Tomás Adolfo Ducó',             N'Buenos Aires',     48000, 'UTC-03:00', -34.644167, -58.395556),
(N'Estadio Libertadores de América',       N'Avellaneda',       49000, 'UTC-03:00', -34.668611, -58.368611);

-- 3) Recorro con WHILE (sin cursor)
DECLARE @fila           INT = 0;
DECLARE @totalFilas     INT;
DECLARE @nombreEstadio  NVARCHAR(400);
DECLARE @ciudad         NVARCHAR(400);
DECLARE @capacidad      INT;
DECLARE @huso           VARCHAR(20);
DECLARE @lat            DECIMAL(9,6);
DECLARE @lon            DECIMAL(9,6);
DECLARE @idSedeOut      INT;

SELECT @totalFilas = MAX(fila) FROM @Sedes;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT
        @nombreEstadio = nombre_estadio,
        @ciudad        = ciudad,
        @capacidad     = capacidad,
        @huso          = huso_horario,
        @lat           = latitud,
        @lon           = longitud
    FROM @Sedes
    WHERE fila = @fila;

    BEGIN TRY
        EXEC Mundial.Sede_Alta
             @nombre_estadio = @nombreEstadio,
             @ciudad         = @ciudad,
             @id_pais        = @idPais,
             @capacidad      = @capacidad,
             @huso_horario   = @huso,
             @latitud        = @lat,
             @longitud       = @lon,
             @id_sede        = @idSedeOut OUTPUT;
    END TRY
    BEGIN CATCH
        PRINT '  (omitida: ' + ERROR_MESSAGE() + ')';
    END CATCH
END
GO

select * from Mundial.Sede
go


/* 
============================================================
   PARTIDOS FASE DE GRUPOS (48) 
============================================================ 
*/

-- 1) Tabla variable con los cruces (por nombre de país y estadio)
DECLARE @Partidos TABLE (
    fila            INT IDENTITY(1,1) PRIMARY KEY,
    grupo           CHAR(1),
    fecha_num       INT,            -- 1, 2 o 3
    local           NVARCHAR(100),
    visitante       NVARCHAR(100),
    nombre_estadio  NVARCHAR(200),
    hora_local      TIME
);

-- Fecha 1: 11/06/2026
INSERT INTO @Partidos (grupo, fecha_num, local, visitante, nombre_estadio, hora_local) VALUES
('A', 1, N'Argentina',      N'Francia',         N'Estadio Monumental Antonio V. Liberti', '13:00'),
('A', 1, N'México',         N'Japon',           N'Estadio Monumental Antonio V. Liberti', '16:00'),
('B', 1, N'Brasil',         N'España',          N'Estadio Mario Alberto Kempes',          '13:00'),
('B', 1, N'USA', N'Marruecos',       N'Estadio Mario Alberto Kempes',          '16:00'),
('C', 1, N'Alemania',       N'Uruguay',         N'Estadio Ciudad de La Plata',            '13:00'),
('C', 1, N'Senegal',        N'Corea del Sur',   N'Estadio Ciudad de La Plata',            '16:00'),
('D', 1, N'Inglaterra',     N'Colombia',        N'Estadio Malvinas Argentinas',           '13:00'),
('D', 1, N'Nigeria',        N'Canadá',          N'Estadio Malvinas Argentinas',           '16:00'),
('E', 1, N'Portugal',       N'Ecuador',         N'Estadio Gigante de Arroyito',           '13:00'),
('E', 1, N'Egipto',         N'Costa Rica',      N'Estadio Gigante de Arroyito',           '16:00'),
('F', 1, N'Italia',         N'Paraguay',        N'Estadio Padre Ernesto Martearena',      '13:00'),
('F', 1, N'Costa de Marfil',        N'Australia',       N'Estadio Padre Ernesto Martearena',      '16:00'),
('G', 1, N'Paises Bajos',   N'Bélgica',         N'Estadio Bicentenario de San Juan',      '13:00'),
('G', 1, N'Croacia',        N'Noruega',       N'Estadio Bicentenario de San Juan',      '16:00'),
('H', 1, N'Suiza',          N'Serbia',          N'Estadio Único de La Plata',             '13:00'),
('H', 1, N'Polonia',        N'Austria',         N'Estadio Único de La Plata',             '16:00'),

-- Fecha 2: 15/06/2026
('A', 2, N'Argentina',      N'México',          N'Estadio Monumental Antonio V. Liberti', '13:00'),
('A', 2, N'Francia',        N'Japon',           N'Estadio Monumental Antonio V. Liberti', '16:00'),
('B', 2, N'Brasil',         N'USA',  N'Estadio Mario Alberto Kempes',          '13:00'),
('B', 2, N'España',         N'Marruecos',       N'Estadio Mario Alberto Kempes',          '16:00'),
('C', 2, N'Alemania',       N'Senegal',         N'Estadio Ciudad de La Plata',            '13:00'),
('C', 2, N'Uruguay',        N'Corea del Sur',   N'Estadio Ciudad de La Plata',            '16:00'),
('D', 2, N'Inglaterra',     N'Nigeria',         N'Estadio Malvinas Argentinas',           '13:00'),
('D', 2, N'Colombia',       N'Canadá',          N'Estadio Malvinas Argentinas',           '16:00'),
('E', 2, N'Portugal',       N'Egipto',          N'Estadio Gigante de Arroyito',           '13:00'),
('E', 2, N'Ecuador',        N'Costa Rica',      N'Estadio Gigante de Arroyito',           '16:00'),
('F', 2, N'Italia',         N'Costa de Marfil',         N'Estadio Padre Ernesto Martearena',      '13:00'),
('F', 2, N'Paraguay',       N'Australia',       N'Estadio Padre Ernesto Martearena',      '16:00'),
('G', 2, N'Paises Bajos',   N'Croacia',         N'Estadio Bicentenario de San Juan',      '13:00'),
('G', 2, N'Bélgica',        N'Noruega',       N'Estadio Bicentenario de San Juan',      '16:00'),
('H', 2, N'Suiza',          N'Polonia',         N'Estadio Único de La Plata',             '13:00'),
('H', 2, N'Serbia',         N'Austria',         N'Estadio Único de La Plata',             '16:00'),

-- Fecha 3: 19/06/2026 (simultáneos por grupo)
('A', 3, N'Argentina',      N'Japon',           N'Estadio Monumental Antonio V. Liberti', '16:00'),
('A', 3, N'Francia',        N'México',          N'Estadio José Amalfitani',               '16:00'),
('B', 3, N'Brasil',         N'Marruecos',       N'Estadio Mario Alberto Kempes',          '16:00'),
('B', 3, N'España',         N'USA',  N'Estadio Tomás Adolfo Ducó',             '16:00'),
('C', 3, N'Alemania',       N'Corea del Sur',   N'Estadio Ciudad de La Plata',            '16:00'),
('C', 3, N'Uruguay',        N'Senegal',         N'Estadio Libertadores de América',       '16:00'),
('D', 3, N'Inglaterra',     N'Canadá',          N'Estadio Malvinas Argentinas',           '16:00'),
('D', 3, N'Colombia',       N'Nigeria',         N'Estadio Único de La Plata',             '16:00'),
('E', 3, N'Portugal',       N'Costa Rica',      N'Estadio Gigante de Arroyito',           '16:00'),
('E', 3, N'Ecuador',        N'Egipto',          N'Estadio Padre Ernesto Martearena',      '16:00'),
('F', 3, N'Italia',         N'Australia',       N'Estadio Bicentenario de San Juan',      '16:00'),
('F', 3, N'Paraguay',       N'Costa de Marfil',         N'Estadio Monumental Antonio V. Liberti', '16:00'),
('G', 3, N'Paises Bajos',   N'Noruega',       N'Estadio Ciudad de La Plata',            '16:00'),
('G', 3, N'Bélgica',        N'Croacia',         N'Estadio Libertadores de América',       '16:00'),
('H', 3, N'Suiza',          N'Austria',         N'Estadio Malvinas Argentinas',           '16:00'),
('H', 3, N'Serbia',         N'Polonia',         N'Estadio Único de La Plata',             '16:00');

-- 2) Recorro con WHILE (sin cursor)
DECLARE @fila             INT = 0;
DECLARE @totalFilas       INT;
DECLARE @grupo            CHAR(1);
DECLARE @fechaNum         INT;
DECLARE @local            NVARCHAR(100);
DECLARE @visitante        NVARCHAR(100);
DECLARE @nombreEstadio    NVARCHAR(200);
DECLARE @horaLocal        TIME;

DECLARE @idSede           INT;
DECLARE @idLocal          INT;
DECLARE @idVisitante      INT;
DECLARE @fechaLocal       DATETIME;
DECLARE @fechaUtc         DATETIME;
DECLARE @fase             VARCHAR(MAX) = 'fasedegrupos';
DECLARE @idPartidoOut     INT;

SELECT @totalFilas = MAX(fila) FROM @Partidos;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT
        @grupo         = grupo,
        @fechaNum      = fecha_num,
        @local         = local,
        @visitante     = visitante,
        @nombreEstadio = nombre_estadio,
        @horaLocal     = hora_local
    FROM @Partidos
    WHERE fila = @fila;

    -- Resuelvo FKs por nombre
    SELECT @idSede      = id_sede      FROM Mundial.Sede     WHERE nombre_estadio = @nombreEstadio;
    SELECT @idLocal     = s.id_seleccion
        FROM Mundial.Seleccion s
        INNER JOIN Mundial.Pais p ON p.id_pais = s.id_pais
        WHERE p.nombre = @local;
    SELECT @idVisitante = s.id_seleccion
        FROM Mundial.Seleccion s
        INNER JOIN Mundial.Pais p ON p.id_pais = s.id_pais
        WHERE p.nombre = @visitante;

    -- Armo fecha_hora_local según fecha_num (11, 15, 19 de junio 2026)
    DECLARE @dia INT = CASE @fechaNum
                          WHEN 1 THEN 11
                          WHEN 2 THEN 15
                          WHEN 3 THEN 19
                       END;
    SET @fechaLocal = DATETIMEFROMPARTS(2026, 6, @dia,
                                        DATEPART(HOUR,   @horaLocal),
                                        DATEPART(MINUTE, @horaLocal),
                                        0, 0);
    SET @fechaUtc = DATEADD(HOUR, 3, @fechaLocal);  -- Argentina es UTC-03:00

    BEGIN TRY
        EXEC Mundial.Partido_Alta
             @id_sede                = @idSede,
             @id_seleccion_local     = @idLocal,
             @id_seleccion_visitante = @idVisitante,
             @fecha_hora_local       = @fechaLocal,
             @fecha_hora_utc         = @fechaUtc,
             @fase                   = @fase,
             @id_partido             = @idPartidoOut OUTPUT;
    END TRY
    BEGIN CATCH
        PRINT '  (omitido: ' + ERROR_MESSAGE() + ')';
    END CATCH
END
GO

--Insercion exitosa
select * from Mundial.Partido
go

USE MundialDeFutbol;
GO

/* 
============================================================
   ALTA de Cuerpo_tecnico para todas las selecciones
============================================================ 
*/

DECLARE @idSeleccion INT = 0;
DECLARE @mensaje     VARCHAR(500);
DECLARE @rc          INT;

WHILE 1 = 1
BEGIN
    -- Próxima selección mayor al último id procesado
    SELECT TOP 1 @idSeleccion = s.id_seleccion
    FROM Mundial.Seleccion s
    WHERE s.id_seleccion > @idSeleccion
    ORDER BY s.id_seleccion;

    IF @@ROWCOUNT = 0
        BREAK;

    PRINT '--- Seleccion id=' + CONVERT(VARCHAR(10), @idSeleccion) + ' ---';

    BEGIN TRY
        SET @mensaje = NULL;
        EXEC @rc = Mundial.usp_Cuerpo_tecnico_Alta
             @id_seleccion = @idSeleccion,
             @mensaje      = @mensaje OUTPUT;

        IF @rc = 0
            PRINT '  OK: ' + ISNULL(@mensaje, 'Cuerpo tecnico creado.');
        ELSE
            PRINT '  OMITIDO: ' + ISNULL(@mensaje, '(sin mensaje)');
    END TRY
    BEGIN CATCH
        PRINT '  ERROR: ' + ERROR_MESSAGE();
    END CATCH
END
GO


select * from Mundial.Cuerpo_tecnico
go


/* 
============================================================
   TÉCNICOS (3 por cuerpo técnico) 
   Total: 32 cuerpos × 3 = 96 técnicos
============================================================ 
*/

-- 1) Tabla variable con los técnicos a insertar
DECLARE @Tecnicos TABLE (
    fila         INT IDENTITY(1,1) PRIMARY KEY,
    nombrePais   NVARCHAR(100),
    nombre       VARCHAR(50),
    apellido     VARCHAR(50),
    rol          VARCHAR(25)
);

INSERT INTO @Tecnicos (nombrePais, nombre, apellido, rol) VALUES
-- GRUPO A
('Argentina',     'Lionel',      'Scaloni',      'DT'),
('Argentina',     'Pablo',       'Aimar',        'AYUDANTE'),
('Argentina',     'Luis',        'Martín',       'PREPARADOR_FISICO'),
('Francia',       'Didier',      'Deschamps',    'DT'),
('Francia',       'Guy',         'Stéphan',      'AYUDANTE'),
('Francia',       'Cyril',       'Moine',        'PREPARADOR_FISICO'),
('México',        'Javier',      'Aguirre',      'DT'),
('México',        'Rafael',      'Márquez',      'AYUDANTE'),
('México',        'Carlos',      'Pecanha',      'PREPARADOR_FISICO'),
('Japon',         'Hajime',      'Moriyasu',     'DT'),
('Japon',         'Ryoichi',     'Maeda',        'AYUDANTE'),
('Japon',         'Yasuhiro',    'Yoshida',      'PREPARADOR_FISICO'),

-- GRUPO B
('Brasil',        'Dorival',     'Júnior',       'DT'),
('Brasil',        'Lucas',       'Silvestre',    'AYUDANTE'),
('Brasil',        'Ricardo',     'Rosa',         'PREPARADOR_FISICO'),
('España',        'Luis',        'de la Fuente', 'DT'),
('España',        'Pablo',       'Amestoy',      'AYUDANTE'),
('España',        'Carlos',      'Cruz',         'PREPARADOR_FISICO'),
('USA','Mauricio',    'Pochettino',   'DT'),
('USA','Jesús',       'Pérez',        'AYUDANTE'),
('USA','Antonio',     'Pintus',       'PREPARADOR_FISICO'),
('Marruecos',     'Walid',       'Regragui',     'DT'),
('Marruecos',     'Rachid',      'Benmahmoud',   'AYUDANTE'),
('Marruecos',     'Hassan',      'El Amrani',    'PREPARADOR_FISICO'),

-- GRUPO C
('Alemania',      'Julian',      'Nagelsmann',   'DT'),
('Alemania',      'Sandro',      'Wagner',       'AYUDANTE'),
('Alemania',      'Nicklas',     'Dietrich',     'PREPARADOR_FISICO'),
('Uruguay',       'Marcelo',     'Bielsa',       'DT'),
('Uruguay',       'Pablo',       'Quiroga',      'AYUDANTE'),
('Uruguay',       'Diego',       'Rodríguez',    'PREPARADOR_FISICO'),
('Senegal',       'Aliou',       'Cissé',        'DT'),
('Senegal',       'Pape',        'Thiaw',        'AYUDANTE'),
('Senegal',       'Mamadou',     'Diop',         'PREPARADOR_FISICO'),
('Corea del Sur', 'Hong',        'Myung-bo',     'DT'),
('Corea del Sur', 'Kim',         'Dong-jin',     'AYUDANTE'),
('Corea del Sur', 'Lee',         'Jae-hong',     'PREPARADOR_FISICO'),

-- GRUPO D
('Inglaterra',    'Thomas',      'Tuchel',       'DT'),
('Inglaterra',    'Anthony',     'Barry',        'AYUDANTE'),
('Inglaterra',    'James',       'Melbourne',    'PREPARADOR_FISICO'),
('Colombia',      'Néstor',      'Lorenzo',      'DT'),
('Colombia',      'Gabriel',     'Cedeño',       'AYUDANTE'),
('Colombia',      'José',        'Rentería',     'PREPARADOR_FISICO'),
('Nigeria',       'Eric',        'Chelle',       'DT'),
('Nigeria',       'Daniel',      'Amokachi',     'AYUDANTE'),
('Nigeria',       'Femi',        'Oladapo',      'PREPARADOR_FISICO'),
('Canadá',        'Jesse',       'Marsch',       'DT'),
('Canadá',        'Mauro',       'Biello',       'AYUDANTE'),
('Canadá',        'Frank',       'Ciampa',       'PREPARADOR_FISICO'),

-- GRUPO E
('Portugal',      'Roberto',     'Martínez',     'DT'),
('Portugal',      'Anthony',     'Barry',        'AYUDANTE'),
('Portugal',      'Richard',     'Evans',        'PREPARADOR_FISICO'),
('Ecuador',       'Sebastián',   'Beccacece',    'DT'),
('Ecuador',       'Nicolás',     'Diez',         'AYUDANTE'),
('Ecuador',       'Luis',        'Martín',       'PREPARADOR_FISICO'),
('Egipto',        'Hossam',      'Hassan',       'DT'),
('Egipto',        'Mohamed',     'Shawky',       'AYUDANTE'),
('Egipto',        'Tarek',       'Mostafa',      'PREPARADOR_FISICO'),
('Costa Rica',    'Claudio',     'Vivas',        'DT'),
('Costa Rica',    'Paulo',       'Wanchope',     'AYUDANTE'),
('Costa Rica',    'Erick',       'Sánchez',      'PREPARADOR_FISICO'),

-- GRUPO F
('Italia',        'Luciano',     'Spalletti',    'DT'),
('Italia',        'Marco',       'Domenichini',  'AYUDANTE'),
('Italia',        'Francesco',   'Cacciapuoti',  'PREPARADOR_FISICO'),
('Paraguay',      'Gustavo',     'Alfaro',       'DT'),
('Paraguay',      'Carlos',      'González',     'AYUDANTE'),
('Paraguay',      'Osvaldo',     'Ferraro',      'PREPARADOR_FISICO'),
('Costa de Marfil',       'Marc',        'Brys',         'DT'),
('Costa de Marfil',       'Eric',        'Batang',       'AYUDANTE'),
('Costa de Marfil',       'Serge',       'Mvondo',       'PREPARADOR_FISICO'),
('Australia',     'Tony',        'Popovic',      'DT'),
('Australia',     'Hayden',      'Foxe',         'AYUDANTE'),
('Australia',     'Andrew',      'Clark',        'PREPARADOR_FISICO'),

-- GRUPO G
('Paises Bajos',  'Ronald',      'Koeman',       'DT'),
('Paises Bajos',  'Erwin',       'Koeman',       'AYUDANTE'),
('Paises Bajos',  'René',        'Wormhoudt',    'PREPARADOR_FISICO'),
('Bélgica',       'Rudi',        'Garcia',       'DT'),
('Bélgica',       'Frédéric',    'Goncalves',    'AYUDANTE'),
('Bélgica',       'Bram',        'Geirnaert',    'PREPARADOR_FISICO'),
('Croacia',       'Zlatko',      'Dalić',        'DT'),
('Croacia',       'Ivica',       'Olić',         'AYUDANTE'),
('Croacia',       'Luka',        'Milanović',    'PREPARADOR_FISICO'),
('Noruega',     'Brian',       'Riemer',       'DT'),
('Noruega',     'Morten',      'Wieghorst',    'AYUDANTE'),
('Noruega',     'Christian',   'Clausen',      'PREPARADOR_FISICO'),

-- GRUPO H
('Suiza',         'Murat',       'Yakin',        'DT'),
('Suiza',         'Giorgio',     'Contini',      'AYUDANTE'),
('Suiza',         'Oliver',      'Rüegg',        'PREPARADOR_FISICO'),
('Serbia',        'Dragan',      'Stojković',    'DT'),
('Serbia',        'Žarko',       'Đurišić',      'AYUDANTE'),
('Serbia',        'Marko',       'Stojanović',   'PREPARADOR_FISICO'),
('Polonia',       'Michał',      'Probierz',     'DT'),
('Polonia',       'Sebastian',   'Mila',         'AYUDANTE'),
('Polonia',       'Remigiusz',   'Rzepka',       'PREPARADOR_FISICO'),
('Austria',       'Ralf',        'Rangnick',     'DT'),
('Austria',       'Lars',        'Kornetka',     'AYUDANTE'),
('Austria',       'Martin',      'Hiden',        'PREPARADOR_FISICO');

-- 2) Recorro con WHILE (sin cursor)
DECLARE @fila            INT = 0;
DECLARE @totalFilas      INT;
DECLARE @nombrePais      NVARCHAR(100);
DECLARE @nombre          VARCHAR(50);
DECLARE @apellido        VARCHAR(50);
DECLARE @rol             VARCHAR(25);
DECLARE @idCuerpoTecnico INT;
DECLARE @mensaje         VARCHAR(500);
DECLARE @rc              INT;

SELECT @totalFilas = MAX(fila) FROM @Tecnicos;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT
        @nombrePais = nombrePais,
        @nombre     = nombre,
        @apellido   = apellido,
        @rol        = rol
    FROM @Tecnicos
    WHERE fila = @fila;

    -- Resuelvo id_cuerpo_tecnico a partir del país
    SELECT @idCuerpoTecnico = ct.id_cuerpo_tecnico
    FROM Mundial.Cuerpo_tecnico ct
    INNER JOIN Mundial.Seleccion s ON s.id_seleccion = ct.id_seleccion
    INNER JOIN Mundial.Pais p      ON p.id_pais       = s.id_pais
    WHERE p.nombre = @nombrePais;


    BEGIN TRY
        SET @mensaje = NULL;
        EXEC @rc = Mundial.usp_Tecnico_Alta
             @id_cuerpo_tecnico = @idCuerpoTecnico,
             @nombre            = @nombre,
             @apellido          = @apellido,
             @rol               = @rol,
             @mensaje           = @mensaje OUTPUT;

        IF @rc = 0
            PRINT '  OK: ' + ISNULL(@mensaje, 'Tecnico creado.');
        ELSE
            PRINT '  OMITIDO: ' + ISNULL(@mensaje, '(sin mensaje)');
    END TRY
    BEGIN CATCH
        PRINT '  ERROR: ' + ERROR_MESSAGE();
    END CATCH
END
GO

select * from Mundial.Tecnico
go

/* 
============================================================
   TERNAS ARBITRALES (8 activas + 2 descartadas)
============================================================ 
*/
DECLARE @Arbitros TABLE (
    rn          INT IDENTITY(1,1) PRIMARY KEY,
    id_arbitro  INT,
    apellido    VARCHAR(50),
    id_pais     INT
);

INSERT INTO @Arbitros (id_arbitro, apellido, id_pais)
SELECT id_arbitro, apellido, id_pais
FROM Mundial.Arbitro WHERE habilitado = 1
ORDER BY id_arbitro;

DECLARE @totalArbitros INT;
SELECT @totalArbitros = COUNT(*) FROM @Arbitros;

IF @totalArbitros < 5
BEGIN
    PRINT 'ERROR: se necesitan al menos 5 árbitros habilitados.';
    RETURN;
END

DECLARE @idPartido       INT = 0;
DECLARE @idLocal         INT;
DECLARE @idVisitante     INT;
DECLARE @idPaisLocal     INT;
DECLARE @idPaisVisitante INT;
DECLARE @idPrincipal     INT;
DECLARE @idAsist1        INT;
DECLARE @idAsist2        INT;
DECLARE @idCuarto        INT;
DECLARE @idVar           INT;
DECLARE @offset          INT = 0;
DECLARE @idTernaOut      INT;

WHILE 1 = 1
BEGIN
    SELECT TOP 1
        @idPartido   = p.id_partido,
        @idLocal     = p.id_seleccion_local,
        @idVisitante = p.id_seleccion_visitante
    FROM Mundial.Partido p
    WHERE p.id_partido > @idPartido
      AND p.fase = 'fasedegrupos'
      AND NOT EXISTS (SELECT 1 FROM Mundial.Terna_Arbitral t WHERE t.id_partido = p.id_partido)
    ORDER BY p.id_partido;

    IF @@ROWCOUNT = 0 BREAK;

    SELECT @idPaisLocal     = id_pais FROM Mundial.Seleccion WHERE id_seleccion = @idLocal;
    SELECT @idPaisVisitante = id_pais FROM Mundial.Seleccion WHERE id_seleccion = @idVisitante;

    DECLARE @Elegidos TABLE (
        orden      INT IDENTITY(1,1) PRIMARY KEY,
        id_arbitro INT,
        apellido   VARCHAR(50)
    );

    DECLARE @k INT = 0;
    WHILE @k < @totalArbitros AND (SELECT COUNT(*) FROM @Elegidos) < 5
    BEGIN
        SET @k = @k + 1;
        DECLARE @idx INT = ((@offset + @k - 1) % @totalArbitros) + 1;
        DECLARE @idCand   INT;
        DECLARE @apeCand  VARCHAR(50);
        DECLARE @paisCand INT;

        SELECT @idCand = id_arbitro, @apeCand = apellido, @paisCand = id_pais
        FROM @Arbitros WHERE rn = @idx;

        IF @paisCand NOT IN (@idPaisLocal, @idPaisVisitante)
            INSERT INTO @Elegidos (id_arbitro, apellido) VALUES (@idCand, @apeCand);
    END

    IF (SELECT COUNT(*) FROM @Elegidos) < 5
    BEGIN
        PRINT '  SKIP partido ' + CONVERT(VARCHAR(10), @idPartido) + ': sin 5 árbitros válidos.';
        SET @offset = @offset + 1;
        CONTINUE;
    END

    SELECT @idPrincipal = id_arbitro FROM @Elegidos WHERE orden = 1;
    SELECT @idAsist1    = id_arbitro FROM @Elegidos WHERE orden = 2;
    SELECT @idAsist2    = id_arbitro FROM @Elegidos WHERE orden = 3;
    SELECT @idCuarto    = id_arbitro FROM @Elegidos WHERE orden = 4;
    SELECT @idVar       = id_arbitro FROM @Elegidos WHERE orden = 5;

    PRINT '--- Partido id=' + CONVERT(VARCHAR(10), @idPartido) + ' ---';

    BEGIN TRY
        SET @idTernaOut = NULL;
        EXEC MfSPabm.Terna_Arbitral_Alta
             @id_partido           = @idPartido,
             @id_arbitro_principal = @idPrincipal,
             @id_asistente_1       = @idAsist1,
             @id_asistente_2       = @idAsist2,
             @id_cuarto_arbitro    = @idCuarto,
             @id_arbitro_var       = @idVar,
             @estado               = 'Activa',
             @motivo_descarte      = NULL,
             @id_terna             = @idTernaOut OUTPUT;

        PRINT '  OK: terna id=' + CONVERT(VARCHAR(10), @idTernaOut);
    END TRY
    BEGIN CATCH
        PRINT '  ERROR: ' + ERROR_MESSAGE();
    END CATCH

    SET @offset = @offset + 1;
END
GO

select * from Mundial.Terna_Arbitral
go

select * from Mundial.Arbitro_terna
go

select * from Mundial.Partido
go

USE MundialDeFutbol;
GO

/* 
============================================================
   GOLES 
============================================================ 
*/

-- 1) Tabla variable con los goles a insertar
--    (partido, autor por apellido, asistente por apellido opcional)
DECLARE @Goles TABLE (
    fila             INT IDENTITY(1,1) PRIMARY KEY,
    pais_local       NVARCHAR(100),
    pais_visitante   NVARCHAR(100),
    apellido_autor   VARCHAR(50),
    apellido_asist   VARCHAR(50),   -- NULL si no hay asistencia
    minuto           INT,
    tipo             VARCHAR(50),
    periodo          VARCHAR(MAX)
);

INSERT INTO @Goles (pais_local, pais_visitante, apellido_autor, apellido_asist, minuto, tipo, periodo) VALUES
-- Partido 1: Argentina vs Francia (grupo A)
(N'Argentina', N'Francia', 'Messi',     'Álvarez',   23, 'Jugada',      'Primer tiempo'),
(N'Argentina', N'Francia', 'Mbappé',    'Griezmann', 45, 'Penal',       'Primer tiempo'),
(N'Argentina', N'Francia', 'Alvarez',   'Messi',     67, 'Jugada',      'Segundo tiempo'),
(N'Argentina', N'Francia', 'Mbappé',    NULL,        89, 'Cabezazo',    'Segundo tiempo'),

-- Partido 2: México vs Japón (grupo A)
(N'México', N'Japón', 'Lozano', 'Giménez', 12, 'Jugada', 'Primer tiempo'),
(N'México', N'Japón', 'Kubo',   'Mitoma',  58, 'Tiro libre', 'Segundo tiempo'),

-- Partido 3: Brasil vs España (grupo B)
(N'Brasil', N'España', 'Junior',   'Goes',    34, 'Jugada', 'Primer tiempo'),
(N'Brasil', N'España', 'González', 'Morata',  72, 'Jugada', 'Segundo tiempo'),

-- Partido 4: Estados Unidos vs Marruecos (grupo B)
(N'Estados Unidos', N'Marruecos', 'Pulisic', 'McKennie', 41, 'Penal', 'Primer tiempo'),
(N'Estados Unidos', N'Marruecos', 'Ziyech',  'Hakimi',   80, 'Jugada', 'Segundo tiempo'),

-- Partido 5: Alemania vs Uruguay (grupo C)
(N'Alemania', N'Uruguay', 'Musiala', 'Havertz',  18, 'Jugada', 'Primer tiempo'),
(N'Alemania', N'Uruguay', 'Núñez',   'Valverde', 55, 'Cabezazo', 'Segundo tiempo'),
(N'Alemania', N'Uruguay', 'Havertz', 'Kimmich',  78, 'Jugada', 'Segundo tiempo'),

-- Partido 6: Senegal vs Corea del Sur (grupo C)
(N'Senegal', N'Corea del Sur', 'Mané', 'Gueye', 29, 'Jugada', 'Primer tiempo'),
(N'Senegal', N'Corea del Sur', 'Heung-min', 'Kang-in', 63, 'Tiro libre', 'Segundo tiempo'),

-- Partido 7: Inglaterra vs Colombia (grupo D)
(N'Inglaterra', N'Colombia', 'Kane',       'Bellingham', 11, 'Penal', 'Primer tiempo'),
(N'Inglaterra', N'Colombia', 'Díaz',       'Rodríguez',  44, 'Jugada', 'Primer tiempo'),
(N'Inglaterra', N'Colombia', 'Bellingham', NULL,         90, 'Jugada', 'Segundo tiempo'),

-- Partido 8: Nigeria vs Canadá (grupo D)
<<<<<<< HEAD
(8, 'Osimhen',   'Lookman',   37, 'Jugada',      'Primer tiempo'),
(8, 'Davies',    'David',     70, 'Jugada',      'Segundo tiempo'),

-- Partido 9: Portugal vs Ecuador (grupo E)
(9,  'Ronaldo',    'Fernandes', 22, 'Jugada',      'Primer tiempo'),
(9,  'Valencia',   'Caicedo',   55, 'Cabezazo',    'Segundo tiempo'),
(9,  'Fernandes',  'Silva',     78, 'Jugada',      'Segundo tiempo'),

-- Partido 10: Egipto vs Costa Rica (grupo E)
(10, 'Salah',      'Marmoush',  34, 'Jugada',      'Primer tiempo'),
(10, 'Campbell',   'Ugalde',    72, 'Penal',       'Segundo tiempo'),

-- Partido 11: Italia vs Paraguay (grupo F)
(11, 'Chiesa',     'Barella',   19, 'Jugada',      'Primer tiempo'),
(11, 'Sanabria',   'Almirón',   61, 'Cabezazo',    'Segundo tiempo'),

-- Partido 12: Camerún vs Australia (grupo F)
(12, 'Aboubakar',  'Toko Ekambi', 28, 'Jugada',    'Primer tiempo'),
(12, 'Duke',       'Irvine',    83, 'Penal',       'Segundo tiempo'),

-- Partido 13: Países Bajos vs Bélgica (grupo G)
(13, 'Gakpo',      'de Jong',   37, 'Jugada',      'Primer tiempo'),
(13, 'Lukaku',     'De Bruyne', 68, 'Cabezazo',    'Segundo tiempo'),

-- Partido 14: Croacia vs Dinamarca (grupo G)
(14, 'Modrić',     'Kovačić',   44, 'Tiro libre',  'Primer tiempo'),
(14, 'Højlund',    'Eriksen',   77, 'Jugada',      'Segundo tiempo'),

-- Partido 15: Suiza vs Serbia (grupo H)
(15, 'Embolo',     'Xhaka',     26, 'Jugada',      'Primer tiempo'),
(15, 'Vlahović',   'Milinković-Savić', 59, 'Cabezazo', 'Segundo tiempo'),
(15, 'Xhaka',      NULL,        90, 'Penal',       'Segundo tiempo'),

-- Partido 16: Polonia vs Austria (grupo H)
(16, 'Lewandowski', 'Zieliński', 31, 'Jugada',     'Primer tiempo'),
(16, 'Arnautović', 'Sabitzer',  74, 'Cabezazo',    'Segundo tiempo'),

-- ================= FECHA 2 (partidos 17-32) =================
-- Partido 17: Argentina vs México (grupo A)
(17, 'Messi',      'Álvarez',   14, 'Jugada',      'Primer tiempo'),
(17, 'Lozano',     'Giménez',   52, 'Jugada',      'Segundo tiempo'),
(17, 'Álvarez',    'Fernández', 88, 'Cabezazo',    'Segundo tiempo'),

-- Partido 18: Francia vs Japón (grupo A)
(18, 'Mbappé',     'Griezmann', 21, 'Jugada',      'Primer tiempo'),
(18, 'Kubo',       'Mitoma',    67, 'Tiro libre',  'Segundo tiempo'),

-- Partido 19: Brasil vs Estados Unidos (grupo B)
(19, 'Vinícius',   'Rodrygo',   33, 'Jugada',      'Primer tiempo'),
(19, 'Pulisic',    'McKennie',  58, 'Penal',       'Segundo tiempo'),
(19, 'Rodrygo',    'Júnior',    81, 'Jugada',      'Segundo tiempo'),

-- Partido 20: España vs Marruecos (grupo B)
(20, 'Morata',     'Pedri',     27, 'Cabezazo',    'Primer tiempo'),
(20, 'Ziyech',     'Hakimi',    63, 'Jugada',      'Segundo tiempo'),

-- Partido 21: Alemania vs Senegal (grupo C)
(21, 'Havertz',    'Musiala',   11, 'Jugada',      'Primer tiempo'),
(21, 'Mané',       'Gueye',     48, 'Penal',       'Segundo tiempo'),
(21, 'Musiala',    'Kimmich',   76, 'Jugada',      'Segundo tiempo'),

-- Partido 22: Uruguay vs Corea del Sur (grupo C)
(22, 'Núñez',      'Valverde',  39, 'Cabezazo',    'Primer tiempo'),
(22, 'Son',        'Lee',       70, 'Tiro libre',  'Segundo tiempo'),

-- Partido 23: Inglaterra vs Nigeria (grupo D)
(23, 'Kane',       'Bellingham', 18, 'Penal',      'Primer tiempo'),
(23, 'Osimhen',    'Lookman',   55, 'Jugada',      'Segundo tiempo'),

-- Partido 24: Colombia vs Canadá (grupo D)
(24, 'Díaz',       'Rodríguez', 29, 'Jugada',      'Primer tiempo'),
(24, 'David',      'Davies',    62, 'Cabezazo',    'Segundo tiempo'),
(24, 'Durán',      'James',     85, 'Jugada',      'Segundo tiempo'),

-- Partido 25: Portugal vs Egipto (grupo E)
(25, 'Ronaldo',    'Fernandes', 24, 'Jugada',      'Primer tiempo'),
(25, 'Salah',      'Marmoush',  57, 'Penal',       'Segundo tiempo'),

-- Partido 26: Ecuador vs Costa Rica (grupo E)
(26, 'Valencia',   'Caicedo',   36, 'Cabezazo',    'Primer tiempo'),
(26, 'Ugalde',     'Campbell',  79, 'Jugada',      'Segundo tiempo'),

-- Partido 27: Italia vs Camerún (grupo F)
(27, 'Chiesa',     'Barella',   42, 'Jugada',      'Primer tiempo'),
(27, 'Aboubakar',  'Toko Ekambi', 66, 'Penal',    'Segundo tiempo'),

-- Partido 28: Paraguay vs Australia (grupo F)
(28, 'Almirón',    'Sanabria',  16, 'Jugada',      'Primer tiempo'),
(28, 'Duke',       'Irvine',    71, 'Cabezazo',    'Segundo tiempo'),
(28, 'Sanabria',   'Sosa',      90, 'Jugada',      'Segundo tiempo'),

-- Partido 29: Países Bajos vs Croacia (grupo G)
(29, 'Gakpo',      'de Jong',   23, 'Jugada',      'Primer tiempo'),
(29, 'Modrić',     'Kovačić',   64, 'Tiro libre',  'Segundo tiempo'),

-- Partido 30: Bélgica vs Dinamarca (grupo G)
(30, 'Lukaku',     'De Bruyne', 38, 'Cabezazo',    'Primer tiempo'),
(30, 'Højlund',    'Eriksen',   73, 'Jugada',      'Segundo tiempo'),

-- Partido 31: Suiza vs Polonia (grupo H)
(31, 'Embolo',     'Xhaka',     31, 'Jugada',      'Primer tiempo'),
(31, 'Lewandowski', 'Zieliński', 68, 'Penal',     'Segundo tiempo'),

-- Partido 32: Serbia vs Austria (grupo H)
(32, 'Vlahović',   'Milinković-Savić', 21, 'Jugada', 'Primer tiempo'),
(32, 'Arnautović', 'Sabitzer',  58, 'Cabezazo',    'Segundo tiempo'),
(32, 'Mitrović',   'Vlahović',  84, 'Jugada',      'Segundo tiempo'),

-- ================= FECHA 3 (partidos 33-48) =================
-- Partido 33: Argentina vs Japón (grupo A)
(33, 'Messi',      'Álvarez',   12, 'Jugada',      'Primer tiempo'),
(33, 'Kubo',       'Mitoma',    54, 'Tiro libre',  'Segundo tiempo'),
(33, 'Álvarez',    'Messi',     80, 'Penal',       'Segundo tiempo'),

-- Partido 34: Francia vs México (grupo A)
(34, 'Mbappé',     'Griezmann', 17, 'Jugada',      'Primer tiempo'),
(34, 'Lozano',     'Giménez',   63, 'Cabezazo',    'Segundo tiempo'),
(34, 'Griezmann',  'Mbappé',    89, 'Jugada',      'Segundo tiempo'),

-- Partido 35: Brasil vs Marruecos (grupo B)
(35, 'Vinícius',   'Rodrygo',   28, 'Jugada',      'Primer tiempo'),
(35, 'Ziyech',     'Hakimi',    71, 'Penal',       'Segundo tiempo'),

-- Partido 36: España vs Estados Unidos (grupo B)
(36, 'Morata',     'Pedri',     34, 'Cabezazo',    'Primer tiempo'),
(36, 'Pulisic',    'McKennie',  69, 'Jugada',      'Segundo tiempo'),
(36, 'Pedri',      'Morata',    86, 'Jugada',      'Segundo tiempo'),

-- Partido 37: Alemania vs Corea del Sur (grupo C)
(37, 'Havertz',    'Musiala',   19, 'Jugada',      'Primer tiempo'),
(37, 'Son',        'Lee',       58, 'Tiro libre',  'Segundo tiempo'),
(37, 'Musiala',    'Kimmich',   77, 'Jugada',      'Segundo tiempo'),

-- Partido 38: Uruguay vs Senegal (grupo C)
(38, 'Núñez',      'Valverde',  42, 'Cabezazo',    'Primer tiempo'),
(38, 'Mané',       'Gueye',     68, 'Penal',       'Segundo tiempo'),

-- Partido 39: Inglaterra vs Canadá (grupo D)
(39, 'Kane',       'Bellingham', 25, 'Penal',      'Primer tiempo'),
(39, 'David',      'Davies',    61, 'Jugada',      'Segundo tiempo'),
(39, 'Bellingham', 'Saka',      88, 'Jugada',      'Segundo tiempo'),

-- Partido 40: Colombia vs Nigeria (grupo D)
(40, 'Díaz',       'Rodríguez', 33, 'Jugada',      'Primer tiempo'),
(40, 'Osimhen',    'Lookman',   72, 'Cabezazo',    'Segundo tiempo'),

-- Partido 41: Portugal vs Costa Rica (grupo E)
(41, 'Ronaldo',    'Fernandes', 14, 'Jugada',      'Primer tiempo'),
(41, 'Campbell',   'Ugalde',    59, 'Penal',       'Segundo tiempo'),
(41, 'Fernandes',  'Silva',     83, 'Jugada',      'Segundo tiempo'),

-- Partido 42: Ecuador vs Egipto (grupo E)
(42, 'Valencia',   'Caicedo',   29, 'Cabezazo',    'Primer tiempo'),
(42, 'Salah',      'Marmoush',  66, 'Jugada',      'Segundo tiempo'),

-- Partido 43: Italia vs Australia (grupo F)
(43, 'Chiesa',     'Barella',   22, 'Jugada',      'Primer tiempo'),
(43, 'Duke',       'Irvine',    57, 'Cabezazo',    'Segundo tiempo'),
(43, 'Barella',    'Chiesa',    84, 'Jugada',      'Segundo tiempo'),

-- Partido 44: Paraguay vs Camerún (grupo F)
(44, 'Almirón',    'Sanabria',  41, 'Jugada',      'Primer tiempo'),
(44, 'Aboubakar',  'Toko Ekambi', 70, 'Penal',    'Segundo tiempo'),

-- Partido 45: Países Bajos vs Dinamarca (grupo G)
(45, 'Gakpo',      'de Jong',   27, 'Jugada',      'Primer tiempo'),
(45, 'Højlund',    'Eriksen',   62, 'Cabezazo',    'Segundo tiempo'),
(45, 'de Jong',    'Gakpo',     88, 'Jugada',      'Segundo tiempo'),

-- Partido 46: Bélgica vs Croacia (grupo G)
(46, 'Lukaku',     'De Bruyne', 36, 'Jugada',      'Primer tiempo'),
(46, 'Modrić',     'Kovačić',   74, 'Tiro libre',  'Segundo tiempo'),

-- Partido 47: Suiza vs Austria (grupo H)
(47, 'Embolo',     'Xhaka',     18, 'Jugada',      'Primer tiempo'),
(47, 'Arnautović', 'Sabitzer',  55, 'Cabezazo',    'Segundo tiempo'),
(47, 'Xhaka',      'Akanji',    82, 'Penal',       'Segundo tiempo'),

-- Partido 48: Serbia vs Polonia (grupo H)
(48, 'Vlahović',   'Milinković-Savić', 24, 'Jugada', 'Primer tiempo'),
(48, 'Lewandowski', 'Zieliński', 65, 'Penal',      'Segundo tiempo');
=======
(N'Nigeria', N'Canadá', 'Osimhen', 'Lookman', 37, 'Jugada', 'Primer tiempo'),
(N'Nigeria', N'Canadá', 'Davies',  'David',   70, 'Jugada', 'Segundo tiempo');
>>>>>>> origin/main

-- 2) Recorro con WHILE 
DECLARE @fila            INT = 0;
DECLARE @totalFilas      INT;
DECLARE @idPartido       INT;
DECLARE @paisLocal       NVARCHAR(100);
DECLARE @paisVisitante   NVARCHAR(100);
DECLARE @apellidoAutor   VARCHAR(50);
DECLARE @apellidoAsist   VARCHAR(50);
DECLARE @minuto          INT;
DECLARE @tipo            VARCHAR(50);
DECLARE @periodo         VARCHAR(MAX);
DECLARE @idAutor         INT;
DECLARE @idAsist         INT;
DECLARE @idGolOut        INT;

SELECT @totalFilas = MAX(fila) FROM @Goles;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT
        @paisLocal     = pais_local,
        @paisVisitante = pais_visitante,
        @apellidoAutor = apellido_autor,
        @apellidoAsist = apellido_asist,
        @minuto        = minuto,
        @tipo          = tipo,
        @periodo       = periodo
    FROM @Goles WHERE fila = @fila;

    SET @idPartido = NULL;
    SET @idAutor = NULL;
    SET @idAsist = NULL;
    SELECT TOP 1 @idPartido = p.id_partido
    FROM Mundial.Partido p
    JOIN Mundial.Seleccion sl ON sl.id_seleccion = p.id_seleccion_local
    JOIN Mundial.Pais pl ON pl.id_pais = sl.id_pais
    JOIN Mundial.Seleccion sv ON sv.id_seleccion = p.id_seleccion_visitante
    JOIN Mundial.Pais pv ON pv.id_pais = sv.id_pais
    WHERE pl.nombre = @paisLocal
      AND pv.nombre = @paisVisitante
    ORDER BY p.fecha_hora_local;

    IF @idPartido IS NULL
    BEGIN
        PRINT '  SKIP gol fila ' + CONVERT(VARCHAR(3), @fila) +
              ': no existe el partido ' + @paisLocal + ' vs ' + @paisVisitante;
        CONTINUE;
    END

    -- Resuelvo id_jugador_autor (debe pertenecer a una de las 2 selecciones del partido)
    SELECT @idAutor = j.id_jugador
    FROM Mundial.Jugador j
    INNER JOIN Mundial.ListaConvocados lc ON lc.id_lista = j.id_lista_convocados
    INNER JOIN Mundial.Seleccion s ON s.id_seleccion = lc.id_seleccion
    INNER JOIN Mundial.Partido p
        ON p.id_partido = @idPartido
       AND s.id_seleccion IN (p.id_seleccion_local, p.id_seleccion_visitante)
    WHERE j.apellido = @apellidoAutor;

    -- Resuelvo id_jugador_asistencia (opcional)
    IF @apellidoAsist IS NOT NULL
    BEGIN
        SELECT @idAsist = j.id_jugador
        FROM Mundial.Jugador j
        INNER JOIN Mundial.ListaConvocados lc ON lc.id_lista = j.id_lista_convocados
        INNER JOIN Mundial.Seleccion s ON s.id_seleccion = lc.id_seleccion
        INNER JOIN Mundial.Partido p
            ON p.id_partido = @idPartido
           AND s.id_seleccion IN (p.id_seleccion_local, p.id_seleccion_visitante)
        WHERE j.apellido = @apellidoAsist;
    END
    ELSE
        SET @idAsist = NULL;

    IF @idAutor IS NULL
    BEGIN
        PRINT '  SKIP gol fila ' + CONVERT(VARCHAR(3), @fila) +
              ': autor ' + @apellidoAutor + ' no pertenece al partido ' + CONVERT(VARCHAR(10), @idPartido);
        CONTINUE;
    END

    PRINT '--- Partido ' + CONVERT(VARCHAR(10), @idPartido) +
          ' | ' + CONVERT(VARCHAR(10), @idAutor) + ' ' + @apellidoAutor + ' (min ' + CONVERT(VARCHAR(3), @minuto) + ', ' + @tipo + ') ---';

    BEGIN TRY
        SET @idGolOut = NULL;
        EXEC Mundial.Gol_Alta
             @id_partido          = @idPartido,
             @id_jugador_autor    = @idAutor,
             @id_jugador_asistencia = @idAsist,
             @minuto              = @minuto,
             @tipo                = @tipo,
             @periodo             = @periodo,
             @id_gol              = @idGolOut OUTPUT;

        PRINT '  OK: gol id=' + CONVERT(VARCHAR(10), @idGolOut);
    END TRY
    BEGIN CATCH
        PRINT '  ERROR: ' + ERROR_MESSAGE();
    END CATCH

    -- Reseteo @idAsist para el próximo ciclo
    SET @idAsist = NULL;
END
GO

select * from Mundial.Gol
go

USE MundialDeFutbol;
GO

-- Recorro con WHILE
DECLARE @fila           INT = 0;
DECLARE @totalFilas     INT;
DECLARE @idPartido      INT;
DECLARE @apellidoAutor  VARCHAR(50);
DECLARE @apellidoAsist  VARCHAR(50);
DECLARE @minuto         INT;
DECLARE @tipo           VARCHAR(50);
DECLARE @periodo        VARCHAR(MAX);
DECLARE @idAutor        INT;
DECLARE @idAsist        INT;
DECLARE @idGolOut       INT;

SELECT @totalFilas = MAX(fila) FROM @Goles;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT
        @idPartido     = id_partido,
        @apellidoAutor = apellido_autor,
        @apellidoAsist = apellido_asist,
        @minuto        = minuto,
        @tipo          = tipo,
        @periodo       = periodo
    FROM @Goles WHERE fila = @fila;

    -- Resuelvo autor (debe pertenecer al partido)
    SELECT @idAutor = j.id_jugador
    FROM Mundial.Jugador j
    INNER JOIN Mundial.ListaConvocados lc ON lc.id_lista = j.id_lista_convocados
    INNER JOIN Mundial.Seleccion s ON s.id_seleccion = lc.id_seleccion
    INNER JOIN Mundial.Partido p
        ON p.id_partido = @idPartido
       AND s.id_seleccion IN (p.id_seleccion_local, p.id_seleccion_visitante)
    WHERE j.apellido = @apellidoAutor;

    -- Resuelvo asistente (si existe)
    IF @apellidoAsist IS NOT NULL
    BEGIN
        SELECT @idAsist = j.id_jugador
        FROM Mundial.Jugador j
        INNER JOIN Mundial.ListaConvocados lc ON lc.id_lista = j.id_lista_convocados
        INNER JOIN Mundial.Seleccion s ON s.id_seleccion = lc.id_seleccion
        INNER JOIN Mundial.Partido p
            ON p.id_partido = @idPartido
           AND s.id_seleccion IN (p.id_seleccion_local, p.id_seleccion_visitante)
        WHERE j.apellido = @apellidoAsist;
    END
    ELSE
        SET @idAsist = NULL;

    IF @idAutor IS NULL
    BEGIN
        PRINT '  SKIP fila ' + CONVERT(VARCHAR(3), @fila) +
              ': autor ' + @apellidoAutor + ' no pertenece al partido ' + CONVERT(VARCHAR(10), @idPartido);
        SET @idAsist = NULL;
        CONTINUE;
    END

    PRINT '--- Partido ' + CONVERT(VARCHAR(10), @idPartido) +
          ' | ' + @apellidoAutor + ' (min ' + CONVERT(VARCHAR(3), @minuto) + ', ' + @tipo + ') ---';

    BEGIN TRY
        SET @idGolOut = NULL;
        EXEC Mundial.Gol_Alta
             @id_partido           = @idPartido,
             @id_jugador_autor     = @idAutor,
             @id_jugador_asistencia = @idAsist,
             @minuto               = @minuto,
             @tipo                 = @tipo,
             @periodo              = @periodo,
             @id_gol               = @idGolOut OUTPUT;

        PRINT '  OK: gol id=' + CONVERT(VARCHAR(10), @idGolOut);
    END TRY
    BEGIN CATCH
        PRINT '  ERROR: ' + ERROR_MESSAGE();
    END CATCH

    SET @idAsist = NULL;
END
GO

select * from Mundial.Gol
go

/* ============================================================
   RESULTADOS desde Mundial.Gol, usando MfSPabm.Resultado_Alta
   ============================================================ */

-- 1) Conteo de goles por partido y selección
DECLARE @Conteo TABLE (
    id_partido   INT,
    id_seleccion INT,
    goles        INT
);

INSERT INTO @Conteo (id_partido, id_seleccion, goles)
SELECT
    g.id_partido,
    lc.id_seleccion,
    COUNT(*) AS goles
FROM Mundial.Gol g
INNER JOIN Mundial.Jugador j          ON j.id_jugador = g.id_jugador_autor
INNER JOIN Mundial.ListaConvocados lc ON lc.id_lista = j.id_lista_convocados
GROUP BY g.id_partido, lc.id_seleccion;

-- 2) Recorro partidos con goles y sin resultado cargado
DECLARE @idPartido       INT = 0;
DECLARE @idLocal         INT;
DECLARE @idVisitante     INT;
DECLARE @idPaisLocal     INT;
DECLARE @idPaisVisitante INT;
DECLARE @golesLocal      INT;
DECLARE @golesVisitante  INT;
DECLARE @empate          BIT;
DECLARE @idPaisGanador   INT;
DECLARE @idPaisPerdedor  INT;
DECLARE @idResultadoOut  INT;

WHILE 1 = 1
BEGIN
    SELECT TOP 1
        @idPartido   = p.id_partido,
        @idLocal     = p.id_seleccion_local,
        @idVisitante = p.id_seleccion_visitante
    FROM Mundial.Partido p
    WHERE p.id_partido > @idPartido
      AND EXISTS (SELECT 1 FROM Mundial.Gol g WHERE g.id_partido = p.id_partido)
      AND NOT EXISTS (SELECT 1 FROM Mundial.Resultado r WHERE r.id_partido = p.id_partido)
    ORDER BY p.id_partido;

    IF @@ROWCOUNT = 0 BREAK;

    -- País de cada selección
    SELECT @idPaisLocal     = id_pais FROM Mundial.Seleccion WHERE id_seleccion = @idLocal;
    SELECT @idPaisVisitante = id_pais FROM Mundial.Seleccion WHERE id_seleccion = @idVisitante;

    -- Goles de cada selección
    SELECT @golesLocal     = ISNULL(SUM(goles), 0) FROM @Conteo WHERE id_partido = @idPartido AND id_seleccion = @idLocal;
    SELECT @golesVisitante = ISNULL(SUM(goles), 0) FROM @Conteo WHERE id_partido = @idPartido AND id_seleccion = @idVisitante;

    -- Determinar empate / ganador / perdedor
    IF @golesLocal = @golesVisitante
    BEGIN
        SET @empate         = 1;
        SET @idPaisGanador  = NULL;
        SET @idPaisPerdedor = NULL;
    END
    ELSE IF @golesLocal > @golesVisitante
    BEGIN
        SET @empate         = 0;
        SET @idPaisGanador  = @idPaisLocal;
        SET @idPaisPerdedor = @idPaisVisitante;
    END
    ELSE
    BEGIN
        SET @empate         = 0;
        SET @idPaisGanador  = @idPaisVisitante;
        SET @idPaisPerdedor = @idPaisLocal;
    END

    PRINT '--- Partido ' + CONVERT(VARCHAR(10), @idPartido) +
          ' | ' + CONVERT(VARCHAR(3), @golesLocal) + '-' + CONVERT(VARCHAR(3), @golesVisitante) +
          CASE WHEN @empate = 1 THEN ' | Empate'
               ELSE ' | Ganador pais id=' + CONVERT(VARCHAR(10), @idPaisGanador)
          END + ' ---';

    BEGIN TRY
        SET @idResultadoOut = NULL;

        EXEC MfSPabm.Resultado_Alta
             @id_partido       = @idPartido,
             @empate           = @empate,
             @id_pais_ganador  = @idPaisGanador,
             @id_pais_perdedor = @idPaisPerdedor,
             @id_resultado     = @idResultadoOut OUTPUT;

        PRINT '  OK: resultado id=' + CONVERT(VARCHAR(10), @idResultadoOut);
    END TRY
    BEGIN CATCH
        PRINT '  ERROR: ' + ERROR_MESSAGE();
    END CATCH
END
GO

select * from Mundial.Resultado
go

select * from Mundial.Pais
go

/* 
============================================================
   ESQUEMAS TÁCTICOS (formaciones comunes)
============================================================ 
*/

DECLARE @Esquemas TABLE (
    fila    INT IDENTITY(1,1) PRIMARY KEY,
    lineas  VARCHAR(15)
);

INSERT INTO @Esquemas (lineas) VALUES
-- Formaciones con 4 defensores
('4-4-2'),
('4-3-3'),
('4-2-3-1'),
('4-1-4-1'),
('4-5-1'),
('4-4-1-1'),
('4-3-1-2'),
('4-1-3-2'),
('4-2-2-2'),
-- Formaciones con 3 defensores
('3-5-2'),
('3-4-3'),
('3-4-2-1'),
('3-6-1'),
('3-4-1-2'),
-- Formaciones con 5 defensores
('5-3-2'),
('5-4-1'),
('5-2-3');

DECLARE @fila      INT = 0;
DECLARE @totalFilas INT;
DECLARE @lineas    VARCHAR(15);

SELECT @totalFilas = MAX(fila) FROM @Esquemas;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT @lineas = lineas FROM @Esquemas WHERE fila = @fila;

    PRINT '--- Esquema: ' + @lineas + ' ---';

    BEGIN TRY
        EXEC MfSPabm.usp_Esquema_Alta @lineas = @lineas;
        PRINT '  Insertado.';
    END TRY
    BEGIN CATCH
        PRINT '  ERROR: ' + ERROR_MESSAGE();
    END CATCH
END
GO

--Creado correctamente
select * from Mundial.Esquema
go


USE MundialDeFutbol;
GO

/* 
============================================================
   FORMACIONES 
============================================================ 
*/

-- 1) Cargo los esquemas disponibles en una tabla con ROW_NUMBER
DECLARE @Esquemas TABLE (
    rn         INT IDENTITY(1,1) PRIMARY KEY,
    id_esquema INT,
    lineas     VARCHAR(15)
);

INSERT INTO @Esquemas (id_esquema, lineas)
SELECT id_esquema, lineas
FROM Mundial.Esquema
ORDER BY id_esquema;

DECLARE @totalEsquemas INT;
SELECT @totalEsquemas = COUNT(*) FROM @Esquemas;

IF @totalEsquemas = 0
BEGIN
    PRINT 'ERROR: no hay esquemas cargados. Corré primero MfSPabm.usp_Esquema_Alta.';
    RETURN;
END

-- 2) Recorro los partidos y cargo 2 formaciones por partido
DECLARE @idPartido     INT = 0;
DECLARE @idLocal       INT;
DECLARE @idVisitante   INT;
DECLARE @idEsquemaLoc  INT;
DECLARE @idEsquemaVis  INT;
DECLARE @offset        INT = 0;

WHILE 1 = 1
BEGIN
    SELECT TOP 1
        @idPartido   = p.id_partido,
        @idLocal     = p.id_seleccion_local,
        @idVisitante = p.id_seleccion_visitante
    FROM Mundial.Partido p
    WHERE p.id_partido > @idPartido
      AND p.fase = 'fasedegrupos'
    ORDER BY p.id_partido;

    IF @@ROWCOUNT = 0 BREAK;

    -- Rotación de esquemas: local usa uno, visitante usa el siguiente
    DECLARE @posLoc INT = (@offset % @totalEsquemas) + 1;
    DECLARE @posVis INT = ((@offset + 1) % @totalEsquemas) + 1;

    SELECT @idEsquemaLoc = id_esquema FROM @Esquemas WHERE rn = @posLoc;
    SELECT @idEsquemaVis = id_esquema FROM @Esquemas WHERE rn = @posVis;

    PRINT '--- Partido ' + CONVERT(VARCHAR(10), @idPartido) +
          ' | local seleccion=' + CONVERT(VARCHAR(10), @idLocal) +
          ' (esquema ' + CONVERT(VARCHAR(10), @idEsquemaLoc) + ')' +
          ' | visitante seleccion=' + CONVERT(VARCHAR(10), @idVisitante) +
          ' (esquema ' + CONVERT(VARCHAR(10), @idEsquemaVis) + ') ---';

    -- Formación del LOCAL
    BEGIN TRY
        EXEC MfSPabm.usp_Formacion_Alta
             @id_partido   = @idPartido,
             @id_seleccion = @idLocal,
             @id_esquema   = @idEsquemaLoc;
        PRINT '  Local OK';
    END TRY
    BEGIN CATCH
        PRINT '  Local ERROR: ' + ERROR_MESSAGE();
    END CATCH

    -- Formación del VISITANTE
    BEGIN TRY
        EXEC MfSPabm.usp_Formacion_Alta
             @id_partido   = @idPartido,
             @id_seleccion = @idVisitante,
             @id_esquema   = @idEsquemaVis;
        PRINT '  Visitante OK';
    END TRY
    BEGIN CATCH
        PRINT '  Visitante ERROR: ' + ERROR_MESSAGE();
    END CATCH

    SET @offset = @offset + 1;
END
GO

--Cargado correctamente
select * from Mundial.Formacion
go

delete Mundial.Formacion
go

DBCC CHECKIDENT ('Mundial.Formacion', RESEED, 0);
GO

USE MundialDeFutbol;
GO

/* 
============================================================
   POSICIONES (fútbol 11)
============================================================
*/

DECLARE @Posiciones TABLE (
    fila         INT IDENTITY(1,1) PRIMARY KEY,
    nombre       VARCHAR(30),
    abreviatura  VARCHAR(5)
);

INSERT INTO @Posiciones (nombre, abreviatura) VALUES
-- Arqueros
('Arquero',              'ARQ'),
-- Defensores
('Defensor central',     'DFC'),
('Lateral derecho',      'LD'),
('Lateral izquierdo',    'LI'),
-- Mediocampistas
('Mediocampista defensivo', 'MCD'),
('Mediocampista central',   'MC'),
('Mediocampista ofensivo',  'MCO'),
('Volante derecho',         'VD'),
('Volante izquierdo',       'VI'),
-- Delanteros
('Delantero centro',     'DC'),
('Segundo delantero',    'SD'),
('Extremo derecho',      'ED'),
('Extremo izquierdo',    'EI');

DECLARE @fila        INT = 0;
DECLARE @totalFilas  INT;
DECLARE @nombre      VARCHAR(30);
DECLARE @abreviatura VARCHAR(5);
DECLARE @mensaje     VARCHAR(500);
DECLARE @rc          INT;

SELECT @totalFilas = MAX(fila) FROM @Posiciones;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT @nombre = nombre, @abreviatura = abreviatura
    FROM @Posiciones
    WHERE fila = @fila;

    PRINT '--- Posicion: ' + @nombre + ' (' + @abreviatura + ') ---';

    BEGIN TRY
        SET @mensaje = NULL;
        EXEC @rc = MfSPabm.usp_Posicion_Alta
             @nombre      = @nombre,
             @abreviatura = @abreviatura,
             @mensaje     = @mensaje OUTPUT;

        IF @rc = 0
            PRINT '  OK: insertada.';
        ELSE
            PRINT '  OMITIDO: ' + ISNULL(@mensaje, '(sin mensaje)');
    END TRY
    BEGIN CATCH
        PRINT '  ERROR: ' + ERROR_MESSAGE();
    END CATCH
END
GO

--cargadas correctamente
select * from Mundial.Posicion
go

/*
============================================================
   Jugador_Formacion(Con los jugadores de prueba)
============================================================
*/

-- 1) Armo la tabla con (país, apellido, posición)
DECLARE @Alineaciones TABLE (
    fila         INT IDENTITY(1,1) PRIMARY KEY,
    nombrePais   VARCHAR(30),
    apellido     VARCHAR(50),
    posicion     VARCHAR(30)
);

INSERT INTO @Alineaciones (nombrePais, apellido, posicion) VALUES
-- GRUPO A
('Argentina',    'Martínez',    'Arquero'),
('Argentina',    'Messi',       'Mediocampista ofensivo'),
('Argentina',    'Álvarez',     'Delantero centro'),
('Argentina',    'Fernández',   'Mediocampista central'),
('Francia',      'Maignan',     'Arquero'),
('Francia',      'Mbappé',      'Delantero centro'),
('Francia',      'Griezmann',   'Segundo delantero'),
('Francia',      'Tchouaméni',  'Mediocampista defensivo'),
('México',       'Ochoa',       'Arquero'),
('México',       'Lozano',      'Extremo derecho'),
('México',       'Giménez',     'Delantero centro'),
('México',       'Álvarez',     'Mediocampista defensivo'),
('Japon',        'Gonda',       'Arquero'),
('Japon',        'Kubo',        'Mediocampista ofensivo'),
('Japon',        'Mitoma',      'Extremo izquierdo'),
('Japon',        'Endo',        'Mediocampista defensivo'),

-- GRUPO B
('Brasil',       'Becker',      'Arquero'),
('Brasil',       'Júnior',      'Extremo izquierdo'),
('Brasil',       'Goes',        'Extremo derecho'),
('Brasil',       'Santos',      'Mediocampista defensivo'),
('España',       'Simón',       'Arquero'),
('España',       'González',    'Mediocampista central'),
('España',       'Morata',      'Delantero centro'),
('España',       'Hernández',   'Mediocampista defensivo'),
('USA','Turner',     'Arquero'),
('USA','Pulisic',    'Extremo izquierdo'),
('USA','McKennie',   'Mediocampista central'),
('USA','Adams',      'Mediocampista defensivo'),
('Marruecos',    'Bounou',      'Arquero'),
('Marruecos',    'Ziyech',      'Extremo derecho'),
('Marruecos',    'Hakimi',      'Lateral derecho'),
('Marruecos',    'Amrabat',     'Mediocampista defensivo'),

-- GRUPO C
('Alemania',     'Neuer',       'Arquero'),
('Alemania',     'Musiala',     'Mediocampista ofensivo'),
('Alemania',     'Havertz',     'Delantero centro'),
('Alemania',     'Kimmich',     'Mediocampista central'),
('Uruguay',      'Rochet',      'Arquero'),
('Uruguay',      'Valverde',    'Mediocampista central'),
('Uruguay',      'Núñez',       'Delantero centro'),
('Uruguay',      'Araújo',      'Defensor central'),
('Senegal',      'Mendy',       'Arquero'),
('Senegal',      'Mané',        'Extremo izquierdo'),
('Senegal',      'Koulibaly',   'Defensor central'),
('Senegal',      'Gueye',       'Mediocampista defensivo'),
('Corea del Sur','Seung-gyu',   'Arquero'),
('Corea del Sur','Heung-min',   'Extremo izquierdo'),
('Corea del Sur','Kang-in',     'Mediocampista ofensivo'),
('Corea del Sur','Min-jae',     'Defensor central'),

-- GRUPO D
('Inglaterra',   'Pickford',    'Arquero'),
('Inglaterra',   'Bellingham',  'Mediocampista ofensivo'),
('Inglaterra',   'Kane',        'Delantero centro'),
('Inglaterra',   'Saka',        'Extremo derecho'),
('Colombia',     'Ospina',      'Arquero'),
('Colombia',     'Rodríguez',   'Mediocampista ofensivo'),
('Colombia',     'Díaz',        'Extremo izquierdo'),
('Colombia',     'Durán',       'Delantero centro'),
('Nigeria',      'Uzoho',       'Arquero'),
('Nigeria',      'Osimhen',     'Delantero centro'),
('Nigeria',      'Lookman',     'Extremo izquierdo'),
('Nigeria',      'Iwobi',       'Mediocampista central'),
('Canadá',       'Borjan',      'Arquero'),
('Canadá',       'Davies',      'Lateral izquierdo'),
('Canadá',       'David',       'Delantero centro'),
('Canadá',       'Larin',       'Delantero centro'),

-- GRUPO E
('Portugal',     'Costa',       'Arquero'),
('Portugal',     'Ronaldo',     'Delantero centro'),
('Portugal',     'Fernandes',   'Mediocampista ofensivo'),
('Portugal',     'Silva',       'Mediocampista ofensivo'),
('Ecuador',      'Galíndez',    'Arquero'),
('Ecuador',      'Caicedo',     'Mediocampista defensivo'),
('Ecuador',      'Valencia',    'Delantero centro'),
('Ecuador',      'Hincapié',    'Defensor central'),
('Egipto',       'El-Shenawy',  'Arquero'),
('Egipto',       'Salah',       'Extremo derecho'),
('Egipto',       'Marmoush',    'Delantero centro'),
('Egipto',       'Mohamed',     'Mediocampista defensivo'),
('Costa Rica',   'Navas',       'Arquero'),
('Costa Rica',   'Campbell',    'Mediocampista ofensivo'),
('Costa Rica',   'Ugalde',      'Delantero centro'),
('Costa Rica',   'Calvo',       'Defensor central'),

-- GRUPO F
('Italia',       'Donnarumma',  'Arquero'),
('Italia',       'Barella',     'Mediocampista central'),
('Italia',       'Chiesa',      'Extremo derecho'),
('Italia',       'Bastoni',     'Defensor central'),
('Paraguay',     'Sanabria',    'Delantero centro'),
('Paraguay',     'Almirón',     'Extremo derecho'),
('Paraguay',     'Sosa',        'Mediocampista central'),
('Paraguay',     'Gómez',       'Defensor central'),
('Costa de Marfil',      'Onana',       'Arquero'),
('Costa de Marfil',      'Aboubakar',   'Delantero centro'),
('Costa de Marfil',      'Toko Ekambi', 'Extremo izquierdo'),
('Costa de Marfil',      'Zambo Anguissa','Mediocampista defensivo'),
('Australia',    'Ryan',        'Arquero'),
('Australia',    'Irvine',      'Mediocampista central'),
('Australia',    'Duke',        'Delantero centro'),
('Australia',    'Souttar',     'Defensor central'),

-- GRUPO G
('Paises Bajos', 'Verbruggen',  'Arquero'),
('Paises Bajos', 'van Dijk',    'Defensor central'),
('Paises Bajos', 'de Jong',     'Mediocampista central'),
('Paises Bajos', 'Gakpo',       'Extremo izquierdo'),
('Bélgica',      'Casteels',    'Arquero'),
('Bélgica',      'De Bruyne',   'Mediocampista ofensivo'),
('Bélgica',      'Lukaku',      'Delantero centro'),
('Bélgica',      'Doku',        'Extremo derecho'),
('Croacia',      'Livaković',   'Arquero'),
('Croacia',      'Modrić',      'Mediocampista central'),
('Croacia',      'Kovačić',     'Mediocampista central'),
('Croacia',      'Gvardiol',    'Defensor central'),
('Noruega',    'Schmeichel',  'Arquero'),
('Noruega',    'Eriksen',     'Mediocampista ofensivo'),
('Noruega',    'Højlund',     'Delantero centro'),
('Noruega',    'Højbjerg',    'Mediocampista defensivo'),

-- GRUPO H
('Suiza',        'Sommer',      'Arquero'),
('Suiza',        'Xhaka',       'Mediocampista central'),
('Suiza',        'Akanji',      'Defensor central'),
('Suiza',        'Embolo',      'Delantero centro'),
('Serbia',       'Rajković',    'Arquero'),
('Serbia',       'Vlahović',    'Delantero centro'),
('Serbia',       'Milinković-Savić','Mediocampista central'),
('Serbia',       'Mitrović',    'Delantero centro'),
('Polonia',      'Szczęsny',    'Arquero'),
('Polonia',      'Lewandowski', 'Delantero centro'),
('Polonia',      'Zieliński',   'Mediocampista ofensivo'),
('Polonia',      'Zalewski',    'Lateral izquierdo'),
('Austria',      'Pentz',       'Arquero'),
('Austria',      'Sabitzer',    'Mediocampista ofensivo'),
('Austria',      'Laimer',      'Mediocampista defensivo'),
('Austria',      'Arnautović',  'Delantero centro');

-- 2) Recorro con WHILE (sin cursor)
DECLARE @fila         INT = 0;
DECLARE @totalFilas   INT;
DECLARE @nombrePais   VARCHAR(30);
DECLARE @apellido     VARCHAR(50);
DECLARE @posicion     VARCHAR(30);
DECLARE @idLista      INT;
DECLARE @idSeleccion  INT;
DECLARE @idJugador    INT;
DECLARE @idPosicion   INT;
DECLARE @idFormacion  INT;
DECLARE @mensaje      VARCHAR(500);
DECLARE @rc           INT;

SELECT @totalFilas = MAX(fila) FROM @Alineaciones;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT @nombrePais = nombrePais,
           @apellido   = apellido,
           @posicion   = posicion
    FROM @Alineaciones
    WHERE fila = @fila;

    -- 1) Resuelvo la selección y lista de convocados del país
    SET @idSeleccion = NULL;
    SET @idLista = NULL;
    SELECT @idSeleccion = s.id_seleccion, @idLista = lc.id_lista
    FROM Mundial.Seleccion s
    INNER JOIN Mundial.Pais p ON p.id_pais = s.id_pais
    INNER JOIN Mundial.ListaConvocados lc ON lc.id_seleccion = s.id_seleccion
    WHERE p.nombre = @nombrePais;

    IF @idLista IS NULL
    BEGIN
        PRINT '  SKIP: no hay lista para ' + @nombrePais;
        CONTINUE;
    END

    -- 2) Resuelvo el jugador por apellido dentro de la lista
    SET @idJugador = NULL;
    SELECT @idJugador = j.id_jugador
    FROM Mundial.Jugador j
    WHERE j.id_lista_convocados = @idLista
      AND j.apellido = @apellido;

    IF @idJugador IS NULL
    BEGIN
        PRINT '  SKIP: jugador ' + @apellido + ' no encontrado en ' + @nombrePais;
        CONTINUE;
    END

    -- 3) Resuelvo la posición por nombre
    SET @idPosicion = NULL;
    SELECT @idPosicion = id_posicion
    FROM Mundial.Posicion
    WHERE nombre = @posicion;

    IF @idPosicion IS NULL
    BEGIN
        PRINT '  SKIP: posición ' + @posicion + ' no encontrada';
        CONTINUE;
    END

    -- 4) Resuelvo la formación del partido donde juega la selección
    --    (elijo la primera formación de la selección, por id)
    SET @idFormacion = NULL;
    SELECT TOP 1 @idFormacion = f.id_formacion
    FROM Mundial.Formacion f
    WHERE f.id_seleccion = @idSeleccion
    ORDER BY f.id_formacion;

    IF @idFormacion IS NULL
    BEGIN
        PRINT '  SKIP: no hay formación para ' + @nombrePais;
        CONTINUE;
    END

    PRINT '--- ' + @nombrePais + ' | ' + @apellido + ' (' + @posicion + ') | formacion ' +
          CONVERT(VARCHAR(10), @idFormacion) + ' ---';

    BEGIN TRY
        SET @mensaje = NULL;
        EXEC @rc = MfSPabm.usp_Jugador_Formacion_Alta
             @id_formacion = @idFormacion,
             @id_jugador   = @idJugador,
             @id_posicion  = @idPosicion,
             @es_titular   = 1;

        IF @rc = 0
            PRINT '  OK: titular insertado.';
        ELSE
            PRINT '  OMITIDO: ' + ISNULL(@mensaje, '(sin mensaje)');
    END TRY
    BEGIN CATCH
        PRINT '  ERROR: ' + ERROR_MESSAGE();
    END CATCH
END
GO


select * from Mundial.Jugador_Formacion
go
DBCC CHECKIDENT ('Mundial.Jugador_Formacion', RESEED, 0);
GO

USE MundialDeFutbol;
GO

/* 
============================================================
   TARJETAS con casos de expulsión y acumulación
============================================================ 
*/

DECLARE @Tarjetas TABLE (
    fila         INT IDENTITY(1,1) PRIMARY KEY,
    id_partido   INT,
    apellido     VARCHAR(50),
    minuto       INT,
    motivo       VARCHAR(MAX),
    color        VARCHAR(MAX)
);

INSERT INTO @Tarjetas (id_partido, apellido, minuto, motivo, color) VALUES

-- ============================================================
-- CASO 1: EXPULSIÓN POR ROJA DIRECTA
-- Fernández (Argentina) ve roja directa en el partido 1 (vs Francia)
-- → NO juega el partido 17 (Argentina vs México)
-- ============================================================
(1, 'Fernández',   72, 'Roja directa por conducta violenta', 'Roja'),

-- ============================================================
-- CASO 2: EXPULSIÓN POR DOBLE AMARILLA
-- Tchouaméni (Francia) ve 2 amarillas en el partido 1 (vs Argentina)
-- → NO juega el partido 17 (Francia vs Japón)
-- ============================================================
(1, 'Tchouaméni',  34, 'Primera amarilla - falta táctica',   'Amarilla'),
(1, 'Tchouaméni',  78, 'Segunda amarilla - retraso de juego','Amarilla'),

-- ============================================================
-- CASO 3: ACUMULACIÓN DE AMARILLAS EN PARTIDOS DISTINTOS
-- Messi (Argentina) ve amarilla en partido 1 y en partido 17
-- → NO juega el partido 33 (Argentina vs Japón)
-- ============================================================
(1,  'Messi',      45, 'Amarilla - protestar al árbitro',    'Amarilla'),
(17, 'Messi',      60, 'Amarilla - falta táctica',           'Amarilla'),

-- ============================================================
-- TARJETAS NORMALES (sin suspensión)
-- ============================================================

-- Partido 2: México vs Japón
(2, 'Álvarez',     28, 'Falta dura en mediocampo',           'Amarilla'),
(2, 'Endo',        81, 'Retraso de juego',                   'Amarilla'),

-- Partido 3: Brasil vs España
(3, 'Santos',      45, 'Falta táctica',                      'Amarilla'),
(3, 'Hernández',   88, 'Falta dura',                         'Amarilla'),

-- Partido 4: Estados Unidos vs Marruecos
(4, 'Adams',       52, 'Falta táctica',                      'Amarilla'),
(4, 'Amrabat',     90, 'Conducta violenta',                  'Roja'),

-- Partido 5: Alemania vs Uruguay
(5, 'Kimmich',     23, 'Protestar al árbitro',              'Amarilla'),
(5, 'Araújo',      67, 'Falta dura',                         'Amarilla'),

-- Partido 6: Senegal vs Corea del Sur
(6, 'Gueye',       39, 'Falta táctica',                      'Amarilla'),
(6, 'Min-jae',     75, 'Doble amarilla',                     'Roja'),

-- Partido 7: Inglaterra vs Colombia
(7, 'Kane',        58, 'Simulación',                         'Amarilla'),
(7, 'Durán',       84, 'Falta dura',                         'Amarilla'),

-- Partido 8: Nigeria vs Canadá
(8, 'Iwobi',       31, 'Falta táctica',                      'Amarilla'),
(8, 'Larin',       66, 'Retraso de juego',                   'Amarilla'),

-- Partido 9: Portugal vs Ecuador
(9, 'Fernandes',   44, 'Protestar al árbitro',              'Amarilla'),
(9, 'Caicedo',     79, 'Falta dura',                         'Amarilla'),

-- Partido 10: Egipto vs Costa Rica
(10, 'Mohamed',    29, 'Falta táctica',                      'Amarilla'),
(10, 'Calvo',      87, 'Conducta violenta',                  'Roja'),

-- Partido 11: Italia vs Paraguay
(11, 'Barella',    35, 'Falta táctica',                      'Amarilla'),
(11, 'Gómez',      68, 'Falta dura',                         'Amarilla'),

-- Partido 12: Camerún vs Australia
(12, 'Zambo Anguissa', 41, 'Protestar al árbitro',          'Amarilla'),
(12, 'Souttar',    73, 'Doble amarilla',                     'Roja'),

-- Partido 13: Países Bajos vs Bélgica
(13, 'de Jong',    26, 'Falta táctica',                      'Amarilla'),
(13, 'Doku',       62, 'Simulación',                         'Amarilla'),

-- Partido 14: Croacia vs Dinamarca
(14, 'Kovačić',    48, 'Falta táctica',                      'Amarilla'),
(14, 'Højbjerg',   85, 'Falta dura',                         'Amarilla'),

-- Partido 15: Suiza vs Serbia
(15, 'Xhaka',      33, 'Protestar al árbitro',              'Amarilla'),
(15, 'Mitrović',   71, 'Conducta violenta',                  'Roja'),

-- Partido 16: Polonia vs Austria
(16, 'Zieliński',  54, 'Falta táctica',                      'Amarilla'),
(16, 'Laimer',     89, 'Retraso de juego',                   'Amarilla');

-- Recorro con WHILE (sin cursor)
DECLARE @fila         INT = 0;
DECLARE @totalFilas   INT;
DECLARE @idPartido    INT;
DECLARE @apellido     VARCHAR(50);
DECLARE @minuto       INT;
DECLARE @motivo       VARCHAR(MAX);
DECLARE @color        VARCHAR(MAX);
DECLARE @idJugador    INT;
DECLARE @idTarjetaOut INT;

SELECT @totalFilas = MAX(fila) FROM @Tarjetas;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT
        @idPartido = id_partido,
        @apellido  = apellido,
        @minuto    = minuto,
        @motivo    = motivo,
        @color     = color
    FROM @Tarjetas WHERE fila = @fila;

    -- Resuelvo id_jugador (debe pertenecer al partido)
    SELECT @idJugador = j.id_jugador
    FROM Mundial.Jugador j
    INNER JOIN Mundial.ListaConvocados lc ON lc.id_lista = j.id_lista_convocados
    INNER JOIN Mundial.Seleccion s ON s.id_seleccion = lc.id_seleccion
    INNER JOIN Mundial.Partido p
        ON p.id_partido = @idPartido
       AND s.id_seleccion IN (p.id_seleccion_local, p.id_seleccion_visitante)
    WHERE j.apellido = @apellido;

    IF @idJugador IS NULL
    BEGIN
        PRINT '  SKIP fila ' + CONVERT(VARCHAR(3), @fila) +
              ': jugador ' + @apellido + ' no pertenece al partido ' + CONVERT(VARCHAR(10), @idPartido);
        CONTINUE;
    END

    PRINT '--- Partido ' + CONVERT(VARCHAR(10), @idPartido) +
          ' | ' + @apellido + ' (min ' + CONVERT(VARCHAR(3), @minuto) + ', ' + @color + ') ---';

    BEGIN TRY
        SET @idTarjetaOut = NULL;
        EXEC MfSPabm.Tarjeta_Alta
             @id_partido = @idPartido,
             @id_jugador = @idJugador,
             @minuto     = @minuto,
             @motivo     = @motivo,
             @color      = @color,
             @id_tarjeta = @idTarjetaOut OUTPUT;

        PRINT '  OK: tarjeta id=' + CONVERT(VARCHAR(10), @idTarjetaOut);
    END TRY
    BEGIN CATCH
        PRINT '  ERROR: ' + ERROR_MESSAGE();
    END CATCH
END
GO

select * from Mundial.Tarjeta
go

USE MundialDeFutbol;
GO

/* 
============================================================
   EXPULSIONES (vinculadas a tarjetas existentes)
============================================================ 
*/

-- 1) Tabla con (partido, apellido, minuto de la tarjeta, tipo expulsión)
DECLARE @Expulsiones TABLE (
    fila          INT IDENTITY(1,1) PRIMARY KEY,
    id_partido    INT,
    apellido      VARCHAR(50),
    minuto        INT,
    tipoexpulsion VARCHAR(MAX)
);

INSERT INTO @Expulsiones (id_partido, apellido, minuto, tipoexpulsion) VALUES
-- Caso 1: Enzo Fernández - roja directa en partido 1
(1,  'Fernández',   72, 'Roja'),
-- Caso 2: Tchouaméni - doble amarilla en partido 1 (la 2da amarilla es la del min 78)
(1,  'Tchouaméni',  78, 'Doble amarilla'),
-- Caso 3: Amrabat - roja directa en partido 4
(4,  'Amrabat',     90, 'Roja'),
-- Caso 4: Calvo - roja directa en partido 10
(10, 'Calvo',       87, 'Roja'),
-- Caso 5: Mitrović - roja directa en partido 15
(15, 'Mitrović',    71, 'Roja'),
-- Caso 6: Min-jae - doble amarilla
(6, 'Min-jae',    75, 'doble amarilla'),
-- Caso 7: Souttar - doble amarilla
(12, 'Souttar',    73, 'doble amarilla');

-- 2) Recorro con WHILE
DECLARE @fila          INT = 0;
DECLARE @totalFilas    INT;
DECLARE @idPartido     INT;
DECLARE @apellido      VARCHAR(50);
DECLARE @minuto        INT;
DECLARE @tipoexpulsion VARCHAR(MAX);
DECLARE @idJugador     INT;
DECLARE @idTarjeta     INT;
DECLARE @idExpulsionOut INT;

SELECT @totalFilas = MAX(fila) FROM @Expulsiones;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT
        @idPartido     = id_partido,
        @apellido      = apellido,
        @minuto        = minuto,
        @tipoexpulsion = tipoexpulsion
    FROM @Expulsiones WHERE fila = @fila;

    -- Resuelvo id_jugador (por apellido, dentro del partido)
    SELECT @idJugador = j.id_jugador
    FROM Mundial.Jugador j
    INNER JOIN Mundial.ListaConvocados lc ON lc.id_lista = j.id_lista_convocados
    INNER JOIN Mundial.Seleccion s ON s.id_seleccion = lc.id_seleccion
    INNER JOIN Mundial.Partido p
        ON p.id_partido = @idPartido
       AND s.id_seleccion IN (p.id_seleccion_local, p.id_seleccion_visitante)
    WHERE j.apellido = @apellido;

    IF @idJugador IS NULL
    BEGIN
        PRINT '  SKIP fila ' + CONVERT(VARCHAR(3), @fila) +
              ': jugador ' + @apellido + ' no pertenece al partido ' + CONVERT(VARCHAR(10), @idPartido);
        CONTINUE;
    END

    -- Resuelvo id_tarjeta (la del jugador en ese partido, en ese minuto)
    SELECT @idTarjeta = t.id_tarjeta
    FROM Mundial.Tarjeta t
    WHERE t.id_partido = @idPartido
      AND t.id_jugador = @idJugador
      AND t.minuto     = @minuto;

    IF @idTarjeta IS NULL
    BEGIN
        PRINT '  SKIP fila ' + CONVERT(VARCHAR(3), @fila) +
              ': no hay tarjeta para ' + @apellido + ' en partido ' +
              CONVERT(VARCHAR(10), @idPartido) + ' min ' + CONVERT(VARCHAR(3), @minuto);
        CONTINUE;
    END

    PRINT '--- Expulsion: ' + @apellido + ' (partido ' + CONVERT(VARCHAR(10), @idPartido) +
          ', min ' + CONVERT(VARCHAR(3), @minuto) + ', tipo ' + @tipoexpulsion + ') ---';

    BEGIN TRY
        SET @idExpulsionOut = NULL;
        EXEC MfSPabm.Expulsion_Alta
             @id_tarjeta    = @idTarjeta,
             @tipoexpulsion = @tipoexpulsion,
             @id_expulsion  = @idExpulsionOut OUTPUT;

        PRINT '  OK: expulsion id=' + CONVERT(VARCHAR(10), @idExpulsionOut);
    END TRY
    BEGIN CATCH
        PRINT '  ERROR: ' + ERROR_MESSAGE();
    END CATCH
END
GO

select * from Mundial.Expulsion
go


USE MundialDeFutbol;
GO

/* 
============================================================
   ESPACIOS PUBLICITARIOS (4 por sede)
============================================================ 
*/

-- 1) Tabla variable con las sedes y descripciones
DECLARE @Espacios TABLE (
    fila             INT IDENTITY(1,1) PRIMARY KEY,
    nombre_estadio   NVARCHAR(200),
    numero_espacio   TINYINT,
    descripcion      VARCHAR(100)
);

-- Para cada sede, 4 espacios con descripciones variadas
-- Uso los 12 estadios del script de sedes
INSERT INTO @Espacios (nombre_estadio, numero_espacio, descripcion) VALUES
-- Estadio Monumental (Buenos Aires)
(N'Estadio Monumental Antonio V. Liberti', 1, 'Cartel LED principal - Frente a cámara'),
(N'Estadio Monumental Antonio V. Liberti', 2, 'Valla perimetral sector popular'),
(N'Estadio Monumental Antonio V. Liberti', 3, 'Pantalla gigante marcador'),
(N'Estadio Monumental Antonio V. Liberti', 4, 'Backing campo de juego'),

-- La Bombonera (Buenos Aires)
(N'Estadio Alberto J. Armando (La Bombonera)', 1, 'Cartel LED tribuna lateral'),
(N'Estadio Alberto J. Armando (La Bombonera)', 2, 'Valla perimetral popular'),
(N'Estadio Alberto J. Armando (La Bombonera)', 3, 'Pantalla sector visitante'),
(N'Estadio Alberto J. Armando (La Bombonera)', 4, 'Backing campo de juego'),

-- Ciudad de La Plata
(N'Estadio Ciudad de La Plata', 1, 'Cartel LED principal'),
(N'Estadio Ciudad de La Plata', 2, 'Valla perimetral sector A'),
(N'Estadio Ciudad de La Plata', 3, 'Pantalla gigante'),
(N'Estadio Ciudad de La Plata', 4, 'Backing campo'),

-- Mario Alberto Kempes (Córdoba)
(N'Estadio Mario Alberto Kempes', 1, 'Cartel LED principal'),
(N'Estadio Mario Alberto Kempes', 2, 'Valla perimetral'),
(N'Estadio Mario Alberto Kempes', 3, 'Pantalla marcador'),
(N'Estadio Mario Alberto Kempes', 4, 'Backing campo'),

-- Malvinas Argentinas (Mendoza)
(N'Estadio Malvinas Argentinas', 1, 'Cartel LED principal'),
(N'Estadio Malvinas Argentinas', 2, 'Valla perimetral'),
(N'Estadio Malvinas Argentinas', 3, 'Pantalla sector visitante'),
(N'Estadio Malvinas Argentinas', 4, 'Backing campo'),

-- Gigante de Arroyito (Rosario)
(N'Estadio Gigante de Arroyito', 1, 'Cartel LED principal'),
(N'Estadio Gigante de Arroyito', 2, 'Valla perimetral'),
(N'Estadio Gigante de Arroyito', 3, 'Pantalla marcador'),
(N'Estadio Gigante de Arroyito', 4, 'Backing campo'),

-- Padre Ernesto Martearena (Salta)
(N'Estadio Padre Ernesto Martearena', 1, 'Cartel LED principal'),
(N'Estadio Padre Ernesto Martearena', 2, 'Valla perimetral'),
(N'Estadio Padre Ernesto Martearena', 3, 'Pantalla marcador'),
(N'Estadio Padre Ernesto Martearena', 4, 'Backing campo'),

-- Bicentenario de San Juan
(N'Estadio Bicentenario de San Juan', 1, 'Cartel LED principal'),
(N'Estadio Bicentenario de San Juan', 2, 'Valla perimetral'),
(N'Estadio Bicentenario de San Juan', 3, 'Pantalla marcador'),
(N'Estadio Bicentenario de San Juan', 4, 'Backing campo'),

-- Único de La Plata
(N'Estadio Único de La Plata', 1, 'Cartel LED principal'),
(N'Estadio Único de La Plata', 2, 'Valla perimetral'),
(N'Estadio Único de La Plata', 3, 'Pantalla marcador'),
(N'Estadio Único de La Plata', 4, 'Backing campo'),

-- José Amalfitani (Buenos Aires)
(N'Estadio José Amalfitani', 1, 'Cartel LED principal'),
(N'Estadio José Amalfitani', 2, 'Valla perimetral'),
(N'Estadio José Amalfitani', 3, 'Pantalla marcador'),
(N'Estadio José Amalfitani', 4, 'Backing campo'),

-- Tomás Adolfo Ducó (Buenos Aires)
(N'Estadio Tomás Adolfo Ducó', 1, 'Cartel LED principal'),
(N'Estadio Tomás Adolfo Ducó', 2, 'Valla perimetral'),
(N'Estadio Tomás Adolfo Ducó', 3, 'Pantalla marcador'),
(N'Estadio Tomás Adolfo Ducó', 4, 'Backing campo'),

-- Libertadores de América (Avellaneda)
(N'Estadio Libertadores de América', 1, 'Cartel LED principal'),
(N'Estadio Libertadores de América', 2, 'Valla perimetral'),
(N'Estadio Libertadores de América', 3, 'Pantalla marcador'),
(N'Estadio Libertadores de América', 4, 'Backing campo');

-- 2) Recorro con WHILE
DECLARE @fila              INT = 0;
DECLARE @totalFilas        INT;
DECLARE @nombreEstadio     NVARCHAR(200);
DECLARE @numeroEspacio     TINYINT;
DECLARE @descripcion       VARCHAR(100);
DECLARE @idEspacio         INT;


SELECT @totalFilas = MAX(fila) FROM @Espacios;

WHILE @fila < @totalFilas
BEGIN
    SET @fila = @fila + 1;

    SELECT
        @nombreEstadio  = nombre_estadio,
        @numeroEspacio  = numero_espacio,
        @descripcion    = descripcion
    FROM @Espacios WHERE fila = @fila;

    SET @idEspacio = (
        SELECT ep.id_espacio FROM Mundial.Espacio_publicitario ep
        JOIN Mundial.Sede s ON s.id_sede = ep.id_sede
        WHERE s.nombre_estadio = @nombreEstadio AND ep.numero_espacio = @numeroEspacio
    );

    IF @idEspacio IS NULL
    BEGIN
        PRINT '  SKIP: no se encontro el panel en la sede.';
        CONTINUE;
    END

    BEGIN TRY
        EXEC MfSPabm.usp_Espacio_publicitario_Modificacion
             @id_espacio = @idEspacio,
             @descripcion = @descripcion;

        PRINT '  OK: panel actualizado.';
    END TRY
    BEGIN CATCH
        PRINT '  ERROR: ' + ERROR_MESSAGE();
    END CATCH

END
GO

select * from Mundial.Espacio_publicitario
go

GO
/* Husos horarios de Pais para Matriz Prime Time (E7) */
UPDATE Mundial.Pais SET huso_horario = CASE nombre
  WHEN 'Argentina' THEN 'UTC-03:00' WHEN 'Brasil' THEN 'UTC-03:00' WHEN 'Uruguay' THEN 'UTC-03:00'
  WHEN 'Colombia' THEN 'UTC-05:00' WHEN 'Ecuador' THEN 'UTC-05:00' WHEN 'Paraguay' THEN 'UTC-04:00'
  WHEN 'Francia' THEN 'UTC+02:00' WHEN 'España' THEN 'UTC+02:00' WHEN 'Alemania' THEN 'UTC+02:00'
  WHEN 'Inglaterra' THEN 'UTC+01:00' WHEN 'Italia' THEN 'UTC+02:00' WHEN 'Portugal' THEN 'UTC+01:00'
  WHEN 'Países Bajos' THEN 'UTC+02:00' WHEN 'Bélgica' THEN 'UTC+02:00' WHEN 'Croacia' THEN 'UTC+02:00'
  WHEN 'Noruega' THEN 'UTC+02:00' WHEN 'Suiza' THEN 'UTC+02:00' WHEN 'Serbia' THEN 'UTC+02:00'
  WHEN 'Polonia' THEN 'UTC+02:00' WHEN 'Austria' THEN 'UTC+02:00' WHEN 'México' THEN 'UTC-06:00'
  WHEN 'Estados Unidos' THEN 'UTC-05:00' WHEN 'Canadá' THEN 'UTC-05:00'
  WHEN 'Costa Rica' THEN 'UTC-06:00' WHEN 'Marruecos' THEN 'UTC+01:00' WHEN 'Senegal' THEN 'UTC+00:00'
  WHEN 'Nigeria' THEN 'UTC+01:00' WHEN 'Egipto' THEN 'UTC+02:00' WHEN 'Costa de Marfil' THEN 'UTC+00:00'
  WHEN 'Japón' THEN 'UTC+09:00' WHEN 'Corea del Sur' THEN 'UTC+09:00'
  WHEN 'Australia' THEN 'UTC+10:00' WHEN 'Chile' THEN 'UTC-04:00' WHEN 'China' THEN 'UTC+08:00'
  WHEN 'Qatar' THEN 'UTC+03:00' WHEN 'Rusia' THEN 'UTC+03:00' WHEN 'Sudáfrica' THEN 'UTC+02:00'
  WHEN 'Suecia' THEN 'UTC+02:00' ELSE huso_horario
END
WHERE nombre IN (
  'Argentina','Brasil','Uruguay','Colombia','Ecuador','Paraguay','Francia','España','Alemania',
  'Inglaterra','Italia','Portugal','Países Bajos','Bélgica','Croacia','Noruega','Suiza','Serbia',
  'Polonia','Austria','México','Estados Unidos','Canadá','Costa Rica','Marruecos','Senegal',
  'Nigeria','Egipto','Costa de Marfil','Japón','Corea del Sur','Australia','Chile','China','Qatar',
  'Rusia','Sudáfrica','Suecia'
);
GO
