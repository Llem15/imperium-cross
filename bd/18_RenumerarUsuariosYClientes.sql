/* =====================================================================================
   18 · RENUMERAR USUARIOS Y CLIENTES (sin huecos, empezando por el administrador = 1)
   Usuario: 1 Lin, 2 Milagros, 3 Pedro, 4 Melani, 5 Ariana, 6 Lucía, 7 Diego, 8 Sofía, 9 Danilo
   Cliente: 1 Melani, 2 Ariana, 3 Lucía, 4 Diego, 5 Sofía, 6 Danilo
   Mueve cada id a su nuevo número y actualiza todas las tablas que lo referencian.
   Ejecutar con la cuenta de Windows (necesita desactivar y volver a validar las FK).
   Respaldo previo: Imperiumcross-bd_antes-octubre-noviembre.bak
   ===================================================================================== */
USE [Imperiumcross-bd];
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRAN;

-- Nuevo número = orden actual (sin huecos).
SELECT id_usuario AS viejo, ROW_NUMBER() OVER (ORDER BY id_usuario) AS nuevo
INTO #mapaUsuario FROM dbo.Usuario;
SELECT id_cliente AS viejo, ROW_NUMBER() OVER (ORDER BY id_cliente) AS nuevo
INTO #mapaCliente FROM dbo.Cliente;

-- Desactivar las FK que apuntan a Usuario o Cliente mientras se mueven los ids.
DECLARE @sql NVARCHAR(MAX) = N'';
SELECT @sql += N'ALTER TABLE ' + QUOTENAME(OBJECT_SCHEMA_NAME(parent_object_id)) + N'.'
             + QUOTENAME(OBJECT_NAME(parent_object_id)) + N' NOCHECK CONSTRAINT ' + QUOTENAME(name) + N';'
FROM sys.foreign_keys WHERE referenced_object_id IN (OBJECT_ID('dbo.Usuario'), OBJECT_ID('dbo.Cliente'));
EXEC sp_executesql @sql;

-- Usuario: copiar, borrar y volver a insertar con el número nuevo.
SELECT * INTO #usuarios FROM dbo.Usuario WHERE id_usuario IN (SELECT viejo FROM #mapaUsuario WHERE viejo <> nuevo);
DELETE FROM dbo.Usuario WHERE id_usuario IN (SELECT id_usuario FROM #usuarios);
SET IDENTITY_INSERT dbo.Usuario ON;
INSERT INTO dbo.Usuario (id_usuario, nombres, apellidos, dni, telefono, correo, contrasena, id_rol, estado, foto, tipo_foto)
SELECT m.nuevo, u.nombres, u.apellidos, u.dni, u.telefono, u.correo, u.contrasena, u.id_rol, u.estado, u.foto, u.tipo_foto
FROM #usuarios u JOIN #mapaUsuario m ON m.viejo = u.id_usuario;
SET IDENTITY_INSERT dbo.Usuario OFF;

-- Cliente: igual, y de paso su id_usuario.
SELECT * INTO #clientes FROM dbo.Cliente;
DELETE FROM dbo.Cliente;
SET IDENTITY_INSERT dbo.Cliente ON;
INSERT INTO dbo.Cliente (id_cliente, id_usuario, fecha_nacimiento, fecha_registro, estado, objetivo)
SELECT mc.nuevo, mu.nuevo, c.fecha_nacimiento, c.fecha_registro, c.estado, c.objetivo
FROM #clientes c
JOIN #mapaCliente mc ON mc.viejo = c.id_cliente
JOIN #mapaUsuario mu ON mu.viejo = c.id_usuario;
SET IDENTITY_INSERT dbo.Cliente OFF;

-- Tablas que referencian al usuario (personal) ...
UPDATE t SET id_entrenador = m.nuevo FROM dbo.AsignacionRutina t JOIN #mapaUsuario m ON m.viejo = t.id_entrenador;
UPDATE t SET id_entrenador = m.nuevo FROM dbo.HorarioEntrenador t JOIN #mapaUsuario m ON m.viejo = t.id_entrenador;
UPDATE t SET id_entrenador = m.nuevo FROM dbo.NotaSeguimiento t JOIN #mapaUsuario m ON m.viejo = t.id_entrenador;
UPDATE t SET id_entrenador = m.nuevo FROM dbo.ReservaEntrenamiento t JOIN #mapaUsuario m ON m.viejo = t.id_entrenador;
UPDATE t SET id_entrenador = m.nuevo FROM dbo.SesionEntrenamiento t JOIN #mapaUsuario m ON m.viejo = t.id_entrenador;
UPDATE t SET id_usuario = m.nuevo FROM dbo.RecuperacionContrasena t JOIN #mapaUsuario m ON m.viejo = t.id_usuario;
UPDATE t SET id_usuario = m.nuevo FROM dbo.Venta t JOIN #mapaUsuario m ON m.viejo = t.id_usuario;

-- ... y al cliente.
UPDATE t SET id_cliente = m.nuevo FROM dbo.AsignacionRutina t JOIN #mapaCliente m ON m.viejo = t.id_cliente;
UPDATE t SET id_cliente = m.nuevo FROM dbo.Asistencia t JOIN #mapaCliente m ON m.viejo = t.id_cliente;
UPDATE t SET id_cliente = m.nuevo FROM dbo.Membresia t JOIN #mapaCliente m ON m.viejo = t.id_cliente;
UPDATE t SET id_cliente = m.nuevo FROM dbo.NotaSeguimiento t JOIN #mapaCliente m ON m.viejo = t.id_cliente;
UPDATE t SET id_cliente = m.nuevo FROM dbo.RegistroComida t JOIN #mapaCliente m ON m.viejo = t.id_cliente;
UPDATE t SET id_cliente = m.nuevo FROM dbo.ReservaEntrenamiento t JOIN #mapaCliente m ON m.viejo = t.id_cliente;
UPDATE t SET id_cliente = m.nuevo FROM dbo.SesionEntrenamiento t JOIN #mapaCliente m ON m.viejo = t.id_cliente;
UPDATE t SET id_cliente = m.nuevo FROM dbo.Venta t JOIN #mapaCliente m ON m.viejo = t.id_cliente;

-- Volver a activar las FK validando todas las filas (si algo quedó mal, falla y se deshace todo).
SET @sql = N'';
SELECT @sql += N'ALTER TABLE ' + QUOTENAME(OBJECT_SCHEMA_NAME(parent_object_id)) + N'.'
             + QUOTENAME(OBJECT_NAME(parent_object_id)) + N' WITH CHECK CHECK CONSTRAINT ' + QUOTENAME(name) + N';'
FROM sys.foreign_keys WHERE referenced_object_id IN (OBJECT_ID('dbo.Usuario'), OBJECT_ID('dbo.Cliente'));
EXEC sp_executesql @sql;

-- Los próximos registros siguen desde el último número.
DECLARE @maxUsuario INT = (SELECT MAX(id_usuario) FROM dbo.Usuario);
DECLARE @maxCliente INT = (SELECT MAX(id_cliente) FROM dbo.Cliente);
DBCC CHECKIDENT ('dbo.Usuario', RESEED, @maxUsuario) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('dbo.Cliente', RESEED, @maxCliente) WITH NO_INFOMSGS;

COMMIT;

SELECT u.id_usuario, u.nombres, u.apellidos, r.nombre_rol, c.id_cliente
FROM dbo.Usuario u JOIN dbo.Rol r ON r.id_rol = u.id_rol
LEFT JOIN dbo.Cliente c ON c.id_usuario = u.id_usuario
ORDER BY u.id_usuario;
