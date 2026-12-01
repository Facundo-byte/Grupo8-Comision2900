/*
    Universidad Nacional de La Matanza
    Materia: 3641 - Bases de Datos Aplicada
    Grupo: 8
    Fecha: 30/11/2026
    Integrantes: Facundo David Iascas, Ramiro Javier De Rogatis, Gonzalo Daniel Cardozo, Thiago Dal Secco
    Descripcion: Entrega 8 - Creacion de roles de seguridad con permisos granulares y de los usuarios asociados, mediante stored procedures
*/

USE MundialDeFutbol;
GO

IF SCHEMA_ID('MfSeguridad') IS NULL EXEC('CREATE SCHEMA MfSeguridad');
GO

-- tabla de resultados, la carga el cargador de resultados
IF OBJECT_ID('Mundial.Resultados', 'U') IS NULL
    CREATE TABLE Mundial.Resultados
    (
        id_resultado           INT IDENTITY(1,1) PRIMARY KEY,
        id_partido             INT REFERENCES Mundial.Partido(id_partido),
        id_seleccion_ganadora  INT,
        id_seleccion_perdedora INT,
        empate                 BIT
    );
GO

-- usuario viejo del primer borrador, queda reemplazado por el gestor de publicidad
IF DATABASE_PRINCIPAL_ID('cargadorDeDatos') IS NOT NULL DROP USER cargadorDeDatos;
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'cargadorDeDatos') DROP LOGIN cargadorDeDatos;
GO

-- alta de resultado (unica forma de escribir en Mundial.Resultados)
CREATE OR ALTER PROCEDURE MfSPabm.Resultado_Alta
    @id_partido             INT,
    @id_seleccion_ganadora  INT = NULL,
    @id_seleccion_perdedora INT = NULL,
    @empate                 BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @local INT, @visitante INT;

    SELECT @local = id_seleccion_local, @visitante = id_seleccion_visitante
    FROM Mundial.Partido
    WHERE id_partido = @id_partido;

    IF @local IS NULL
    BEGIN
        THROW 51510, N'El partido indicado no existe.', 1;
    END

    IF EXISTS (SELECT 1 FROM Mundial.Resultados WHERE id_partido = @id_partido)
    BEGIN
        THROW 51511, N'El partido ya tiene un resultado cargado.', 1;
    END

    IF ISNULL(@empate, 0) = 1
    BEGIN
        IF @id_seleccion_ganadora IS NOT NULL OR @id_seleccion_perdedora IS NOT NULL
        BEGIN
            THROW 51512, N'Un empate no puede tener ganador ni perdedor.', 1;
        END
    END
    ELSE
    BEGIN
        IF @id_seleccion_ganadora IS NULL OR @id_seleccion_perdedora IS NULL
           OR @id_seleccion_ganadora = @id_seleccion_perdedora
           OR @id_seleccion_ganadora NOT IN (@local, @visitante)
           OR @id_seleccion_perdedora NOT IN (@local, @visitante)
        BEGIN
            THROW 51513, N'Ganador y perdedor deben ser las dos selecciones del partido.', 1;
        END
    END

    INSERT INTO Mundial.Resultados (id_partido, id_seleccion_ganadora, id_seleccion_perdedora, empate)
    VALUES (@id_partido, @id_seleccion_ganadora, @id_seleccion_perdedora, ISNULL(@empate, 0));
END;
GO

-- creacion de los roles y sus permisos
CREATE OR ALTER PROCEDURE MfSeguridad.CrearRoles
AS
BEGIN
    SET NOCOUNT ON;

    IF DATABASE_PRINCIPAL_ID('rol_administrador')       IS NULL CREATE ROLE rol_administrador;
    IF DATABASE_PRINCIPAL_ID('rol_cargador_resultados') IS NULL CREATE ROLE rol_cargador_resultados;
    IF DATABASE_PRINCIPAL_ID('rol_gestor_publicidad')   IS NULL CREATE ROLE rol_gestor_publicidad;
    IF DATABASE_PRINCIPAL_ID('rol_consulta')            IS NULL CREATE ROLE rol_consulta;

    -- administrador: control total de la base
    IF NOT EXISTS (
        SELECT 1
        FROM sys.database_role_members AS drm
        JOIN sys.database_principals AS r ON r.principal_id = drm.role_principal_id
        JOIN sys.database_principals AS m ON m.principal_id = drm.member_principal_id
        WHERE r.name = N'db_owner' AND m.name = N'rol_administrador'
    )
        ALTER ROLE db_owner ADD MEMBER rol_administrador;

    -- cargador de resultados: eventos del partido solo por SP
    GRANT EXECUTE ON Mundial.Gol_Alta                TO rol_cargador_resultados;
    GRANT EXECUTE ON Mundial.Gol_Modificar           TO rol_cargador_resultados;
    GRANT EXECUTE ON Mundial.Gol_Baja                TO rol_cargador_resultados;
    GRANT EXECUTE ON MfSPabm.Tarjeta_Alta            TO rol_cargador_resultados;
    GRANT EXECUTE ON MfSPabm.Tarjeta_Modificar       TO rol_cargador_resultados;
    GRANT EXECUTE ON MfSPabm.Tarjeta_Baja            TO rol_cargador_resultados;
    GRANT EXECUTE ON MfSPabm.Expulsion_Alta          TO rol_cargador_resultados;
    GRANT EXECUTE ON MfSPabm.Expulsion_Modificar     TO rol_cargador_resultados;
    GRANT EXECUTE ON MfSPabm.Expulsion_Baja          TO rol_cargador_resultados;
    GRANT EXECUTE ON Mundial.Sustitucion_Alta        TO rol_cargador_resultados;
    GRANT EXECUTE ON Mundial.Sustitucion_Modificar   TO rol_cargador_resultados;
    GRANT EXECUTE ON Mundial.Sustitucion_Baja        TO rol_cargador_resultados;
    GRANT EXECUTE ON MfSPabm.Resultado_Alta          TO rol_cargador_resultados;
    GRANT EXECUTE ON Mundial.usp_Registrar_Amonestacion_Y_Verificar_Suspension TO rol_cargador_resultados;
    GRANT EXECUTE ON Mundial.usp_Verificar_Jugadores_Suspendidos_Partido       TO rol_cargador_resultados;
    GRANT SELECT ON Mundial.Partido      TO rol_cargador_resultados;
    GRANT SELECT ON Mundial.Seleccion    TO rol_cargador_resultados;
    GRANT SELECT ON Mundial.Gol          TO rol_cargador_resultados;
    GRANT SELECT ON Mundial.Tarjeta      TO rol_cargador_resultados;
    GRANT SELECT ON Mundial.Expulsion    TO rol_cargador_resultados;
    GRANT SELECT ON Mundial.Sustitucion  TO rol_cargador_resultados;
    GRANT SELECT ON Mundial.Resultados   TO rol_cargador_resultados;

    -- gestor de publicidad: ABM de publicidad y asignacion de espacios
    IF OBJECT_ID(N'MfSPabm.usp_Anunciante_Alta', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Anunciante_Alta TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Anunciante_Modificacion', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Anunciante_Modificacion TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Anunciante_Baja', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Anunciante_Baja TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Campania_Alta', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Campania_Alta TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Campania_Modificacion', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Campania_Modificacion TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Campania_Baja', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Campania_Baja TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Pieza_publicitaria_Alta', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Pieza_publicitaria_Alta TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Pieza_publicitaria_Modificacion', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Pieza_publicitaria_Modificacion TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Pieza_publicitaria_Baja', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Pieza_publicitaria_Baja TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Pieza_Mercado_Alta', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Pieza_Mercado_Alta TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Pieza_Mercado_Modificacion', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Pieza_Mercado_Modificacion TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Pieza_Mercado_Baja', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Pieza_Mercado_Baja TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Franja_publicitaria_Alta', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Franja_publicitaria_Alta TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Franja_publicitaria_Modificacion', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Franja_publicitaria_Modificacion TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Franja_publicitaria_Baja', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Franja_publicitaria_Baja TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Espacio_publicitario_Alta', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Espacio_publicitario_Alta TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Espacio_publicitario_Modificacion', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Espacio_publicitario_Modificacion TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Espacio_publicitario_Baja', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Espacio_publicitario_Baja TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Anuncios_en_Partido_Alta', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Anuncios_en_Partido_Alta TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Anuncios_en_Partido_Modificacion', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Anuncios_en_Partido_Modificacion TO rol_gestor_publicidad;
    IF OBJECT_ID(N'MfSPabm.usp_Anuncios_en_Partido_Baja', N'P') IS NOT NULL GRANT EXECUTE ON MfSPabm.usp_Anuncios_en_Partido_Baja TO rol_gestor_publicidad;
    GRANT EXECUTE ON Mundial.usp_Asignar_Publicidad_Partido     TO rol_gestor_publicidad;
    GRANT EXECUTE ON Mundial.usp_Simular_PrimeTime_Partido      TO rol_gestor_publicidad;
    GRANT EXECUTE ON Mundial.usp_Inicializar_Espacios_Sede      TO rol_gestor_publicidad;
    GRANT EXECUTE ON MfReportes.Matriz_PrimeTime                TO rol_gestor_publicidad;
    GRANT SELECT ON Mundial.Anunciante           TO rol_gestor_publicidad;
    GRANT SELECT ON Mundial.Campania             TO rol_gestor_publicidad;
    GRANT SELECT ON Mundial.Pieza_publicitaria   TO rol_gestor_publicidad;
    GRANT SELECT ON Mundial.Pieza_Mercado        TO rol_gestor_publicidad;
    GRANT SELECT ON Mundial.Franja_publicitaria  TO rol_gestor_publicidad;
    GRANT SELECT ON Mundial.Espacio_publicitario TO rol_gestor_publicidad;
    GRANT SELECT ON Mundial.Anuncios_en_Partido  TO rol_gestor_publicidad;
    GRANT SELECT ON Mundial.Partido              TO rol_gestor_publicidad;
    GRANT SELECT ON Mundial.Sede                 TO rol_gestor_publicidad;
    GRANT SELECT ON Mundial.Pais                 TO rol_gestor_publicidad;

    -- consulta: solo lectura y reportes
    GRANT SELECT  ON SCHEMA::Mundial   TO rol_consulta;
    GRANT EXECUTE ON SCHEMA::MfReportes TO rol_consulta;
    DENY INSERT, UPDATE, DELETE, EXECUTE ON SCHEMA::Mundial  TO rol_consulta;
    DENY EXECUTE ON SCHEMA::MfSPabm TO rol_consulta;

    -- datos personales: solo el administrador los lee directo (los reportes los exponen via SP)
    DENY SELECT ON Mundial.Jugador TO rol_cargador_resultados, rol_gestor_publicidad, rol_consulta;
    DENY SELECT ON Mundial.Tecnico TO rol_cargador_resultados, rol_gestor_publicidad, rol_consulta;
    DENY SELECT ON Mundial.Arbitro TO rol_cargador_resultados, rol_gestor_publicidad, rol_consulta;
END;
GO

-- alta de login + usuario y asignacion al rol
CREATE OR ALTER PROCEDURE MfSeguridad.CrearUsuarioRol
    @usuario SYSNAME,
    @clave   NVARCHAR(128),
    @rol     SYSNAME
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sql NVARCHAR(MAX);

    IF @usuario IS NULL OR LTRIM(RTRIM(@usuario)) = N'' OR @clave IS NULL OR @rol IS NULL
    BEGIN
        THROW 51501, N'Usuario, clave y rol son obligatorios.', 1;
    END

    IF NOT EXISTS (SELECT 1 FROM sys.database_principals
                   WHERE name = @rol AND type = 'R' AND is_fixed_role = 0)
    BEGIN
        THROW 51502, N'El rol indicado no existe en la base.', 1;
    END

    IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = @usuario)
    BEGIN
        SET @sql = N'CREATE LOGIN ' + QUOTENAME(@usuario)
                 + N' WITH PASSWORD = N''' + REPLACE(@clave, N'''', N'''''')
                 + N''', CHECK_POLICY = ON;';
        EXEC (@sql);
    END

    IF DATABASE_PRINCIPAL_ID(@usuario) IS NULL
    BEGIN
        SET @sql = N'CREATE USER ' + QUOTENAME(@usuario) + N' FOR LOGIN ' + QUOTENAME(@usuario) + N';';
        EXEC (@sql);
    END

    SET @sql = N'ALTER ROLE ' + QUOTENAME(@rol) + N' ADD MEMBER ' + QUOTENAME(@usuario) + N';';
    EXEC (@sql);
END;
GO

-- puesta en marcha
EXEC MfSeguridad.CrearRoles;
GO


EXEC MfSeguridad.CrearUsuarioRol N'administrador',       N'Admin#Mundial2026',    N'rol_administrador';
EXEC MfSeguridad.CrearUsuarioRol N'cargadorDeResultados', N'Resultados#Mundial26', N'rol_cargador_resultados';
EXEC MfSeguridad.CrearUsuarioRol N'gestorDePublicidad',   N'Publicidad#Mundial26', N'rol_gestor_publicidad';
EXEC MfSeguridad.CrearUsuarioRol N'usuarioConsulta',      N'Consulta#Mundial26',   N'rol_consulta';
GO

