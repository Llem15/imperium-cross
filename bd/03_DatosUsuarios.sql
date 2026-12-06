USE [Imperiumcross-bd];
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Rol (nombre_rol, descripcion_rol)
    SELECT rolSeed.nombre_rol, rolSeed.descripcion_rol
    FROM (VALUES
        ('Administrador', 'Gestiona todo el sistema'),
        ('Recepcionista', 'Gestiona pagos, asistencias y ventas'),
        ('Entrenador', 'Gestiona rutinas y ejercicios'),
        ('Cliente', 'Socio del gimnasio')
    ) AS rolSeed(nombre_rol, descripcion_rol)
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.Rol AS rolExistente
        WHERE rolExistente.nombre_rol = rolSeed.nombre_rol
    );

    INSERT INTO dbo.Usuario
        (nombres, apellidos, dni, telefono, correo, contrasena, id_rol)
    SELECT usuarioSeed.nombres,
           usuarioSeed.apellidos,
           usuarioSeed.dni,
           usuarioSeed.telefono,
           usuarioSeed.correo,
           usuarioSeed.contrasena,
           r.id_rol
    FROM (VALUES
        ('Lin', 'Admin', '40265897', '964875123', 'lin.admin@imperiumcross.com', 'Imperium-demo', 'Administrador'),
        ('Milagros', 'Recepción', '45986312', '903781654', 'milagros.recepcion@imperiumcross.com', 'Imperium-demo', 'Recepcionista'),
        ('Pedro', 'Entrenador', '41754986', '997354286', 'pedro.entrenador@imperiumcross.com', 'Imperium-demo', 'Entrenador'),
        ('Melani', 'Cliente', '42498865', '976648321', 'melani@gmail.com', 'Imperium-demo', 'Cliente'),
        ('Juan', 'Pérez Gómez', '49876543', NULL, 'juan.perez@gmail.com', 'Imperium-demo', 'Cliente')
    ) AS usuarioSeed(nombres, apellidos, dni, telefono, correo, contrasena, nombre_rol)
    INNER JOIN dbo.Rol AS r
        ON r.nombre_rol = usuarioSeed.nombre_rol
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.Usuario AS usuarioExistente
        WHERE usuarioExistente.dni = usuarioSeed.dni
    );

    INSERT INTO dbo.Cliente (id_usuario, fecha_nacimiento)
    SELECT u.id_usuario,
           CASE u.dni WHEN '42498865' THEN CONVERT(date, '20000320', 112) END
    FROM dbo.Usuario AS u
    INNER JOIN dbo.Rol AS r
        ON r.id_rol = u.id_rol
       AND r.nombre_rol = 'Cliente'
    WHERE u.dni IN ('42498865', '49876543')
      AND NOT EXISTS (
          SELECT 1
          FROM dbo.Cliente AS clienteExistente
          WHERE clienteExistente.id_usuario = u.id_usuario
      );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO