/*
    Universidad Nacional de La Matanza
    Materia: 3641 - Bases de Datos Aplicada
    Grupo: 8
    Fecha: 27/11/2026
    Integrantes: Facundo David Iascas, Ramiro Javier De Rogatis, Gonzalo Daniel Cardozo, Thiago Dal Secco
    Descripcion: Test de Reporte de resultados
*/
USE MundialDeFutbol
GO

--Resultados todos
exec MfReportes.Resultados_PorPartido
go


--Resultado  por fase
exec MfReportes.Resultados_PorFase 'fasedegrupos'
go

--Resultados por seleccion
exec MfReportes.Resultados_PorSeleccion 1
go









