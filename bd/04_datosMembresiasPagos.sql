USE [Imperiumcross-bd];
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF (SELECT COUNT(*) FROM dbo.PlanMembresia
        WHERE nombre_plan IN ('Plan Básico', 'Plan Premium', 'Plan Pro')) > 3
    BEGIN
        THROW 50020, 'Hay nombres de planes oficiales duplicados; revisa PlanMembresia antes de continuar.', 1;
    END;

    UPDATE dbo.PlanMembresia
    SET descripcion_plan = 'Acceso por 30 dias',
        duracion_dias = 30,
        precio = CASE nombre_plan
            WHEN 'Plan Básico' THEN 39.99
            WHEN 'Plan Premium' THEN 69.99
            WHEN 'Plan Pro' THEN 99.99
        END,
        estado = 1
    WHERE nombre_plan IN ('Plan Básico', 'Plan Premium', 'Plan Pro');

    INSERT INTO dbo.PlanMembresia
        (nombre_plan, descripcion_plan, duracion_dias, precio)
    SELECT planDatos.nombre_plan, 'Acceso por 30 dias', 30, planDatos.precio
    FROM (VALUES
        ('Plan Básico', 39.99),
        ('Plan Premium', 69.99),
        ('Plan Pro', 99.99)
    ) AS planDatos(nombre_plan, precio)
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.PlanMembresia AS existente
        WHERE existente.nombre_plan = planDatos.nombre_plan
    );

    IF EXISTS (
        SELECT 1
        FROM dbo.PlanMembresia AS planAntiguo
        INNER JOIN dbo.Membresia AS membresiaAntigua
            ON membresiaAntigua.id_plan = planAntiguo.id_plan
        WHERE planAntiguo.nombre_plan IN ('Mensual', 'Trimestral', 'Semestral')
    )
    BEGIN
        THROW 50021, 'Un plan antiguo todavía tiene membresías asociadas; resuélvelas antes de ejecutar este paso.', 1;
    END;

    DELETE FROM dbo.PlanMembresia
    WHERE nombre_plan IN ('Mensual', 'Trimestral', 'Semestral');

    IF (SELECT COUNT(*) FROM dbo.PlanMembresia) <> 3
       OR EXISTS (
           SELECT 1
           FROM dbo.PlanMembresia
           WHERE nombre_plan NOT IN ('Plan Básico', 'Plan Premium', 'Plan Pro')
       )
    BEGIN
        THROW 50022, 'PlanMembresia debe contener únicamente Básico, Premium y Pro; revisa filas adicionales.', 1;
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Cliente AS c
        INNER JOIN dbo.Usuario AS u ON u.id_usuario = c.id_usuario
        WHERE u.dni = '42498865'
    )
       OR NOT EXISTS (
        SELECT 1
        FROM dbo.Cliente AS c
        INNER JOIN dbo.Usuario AS u ON u.id_usuario = c.id_usuario
        WHERE u.dni = '49876543'
    )
    BEGIN
        THROW 50023, 'No se encontraron Melani y Juan como clientes. Ejecuta primero 03_DatosUsuarios.sql.', 1;
    END;

    DECLARE @MembresiasEjemplo TABLE (
        dni CHAR(8) NOT NULL,
        nombre_plan VARCHAR(20) NOT NULL,
        fecha_inicio DATE NOT NULL,
        fecha_fin DATE NOT NULL,
        estado VARCHAR(12) NOT NULL,
        fecha_pago DATETIME NOT NULL,
        monto DECIMAL(6,2) NOT NULL,
        metodo_pago VARCHAR(10) NOT NULL,
        estado_pago VARCHAR(10) NOT NULL
    );

    INSERT INTO @MembresiasEjemplo
        (dni, nombre_plan, fecha_inicio, fecha_fin, estado, fecha_pago, monto, metodo_pago, estado_pago)
    VALUES
        ('42498865', 'Plan Básico', '20260927', '20261027', 'Vencida',
         '2026-09-27T10:30:00', 39.99, 'Yape', 'Pagado'),
        ('49876543', 'Plan Premium', '20260927', '20261027', 'Vencida',
         '2026-09-27T11:00:00', 69.99, 'Tarjeta', 'Pendiente');

    UPDATE membresiaExistente
    SET fecha_fin = ejemplo.fecha_fin,
        estado = ejemplo.estado
    FROM dbo.Membresia AS membresiaExistente
    INNER JOIN dbo.Cliente AS c ON c.id_cliente = membresiaExistente.id_cliente
    INNER JOIN dbo.Usuario AS u ON u.id_usuario = c.id_usuario
    INNER JOIN dbo.PlanMembresia AS p ON p.id_plan = membresiaExistente.id_plan
    INNER JOIN @MembresiasEjemplo AS ejemplo
        ON ejemplo.dni = u.dni
       AND ejemplo.nombre_plan = p.nombre_plan
       AND ejemplo.fecha_inicio = membresiaExistente.fecha_inicio
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.Membresia AS otra
        WHERE otra.id_cliente = membresiaExistente.id_cliente
          AND otra.id_plan = membresiaExistente.id_plan
          AND otra.fecha_inicio = ejemplo.fecha_inicio
          AND otra.fecha_fin = ejemplo.fecha_fin
          AND otra.id_membresia <> membresiaExistente.id_membresia
    );

    INSERT INTO dbo.Membresia
        (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
    SELECT c.id_cliente,
           p.id_plan,
           ejemplo.fecha_inicio,
           ejemplo.fecha_fin,
           ejemplo.estado
    FROM @MembresiasEjemplo AS ejemplo
    INNER JOIN dbo.Usuario AS u ON u.dni = ejemplo.dni
    INNER JOIN dbo.Cliente AS c ON c.id_usuario = u.id_usuario
    INNER JOIN dbo.PlanMembresia AS p ON p.nombre_plan = ejemplo.nombre_plan
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.Membresia AS existente
        WHERE existente.id_cliente = c.id_cliente
          AND existente.id_plan = p.id_plan
          AND existente.fecha_inicio = ejemplo.fecha_inicio
          AND existente.fecha_fin = ejemplo.fecha_fin
    );

    UPDATE pagoExistente
    SET monto = ejemplo.monto,
        metodo_pago = ejemplo.metodo_pago,
        tipo_pago = 'Membresia',
        estado_pago = ejemplo.estado_pago
    FROM dbo.Pago AS pagoExistente
    INNER JOIN dbo.Membresia AS m ON m.id_membresia = pagoExistente.id_membresia
    INNER JOIN dbo.Cliente AS c ON c.id_cliente = m.id_cliente
    INNER JOIN dbo.Usuario AS u ON u.id_usuario = c.id_usuario
    INNER JOIN dbo.PlanMembresia AS p ON p.id_plan = m.id_plan
    INNER JOIN @MembresiasEjemplo AS ejemplo
        ON ejemplo.dni = u.dni
       AND ejemplo.nombre_plan = p.nombre_plan
       AND ejemplo.fecha_inicio = m.fecha_inicio
       AND ejemplo.fecha_fin = m.fecha_fin
       AND ejemplo.fecha_pago = pagoExistente.fecha_pago;

    INSERT INTO dbo.Pago
        (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago)
    SELECT m.id_membresia,
           ejemplo.fecha_pago,
           ejemplo.monto,
           ejemplo.metodo_pago,
           'Membresia',
           ejemplo.estado_pago
    FROM @MembresiasEjemplo AS ejemplo
    INNER JOIN dbo.Usuario AS u ON u.dni = ejemplo.dni
    INNER JOIN dbo.Cliente AS c ON c.id_usuario = u.id_usuario
    INNER JOIN dbo.PlanMembresia AS p ON p.nombre_plan = ejemplo.nombre_plan
    INNER JOIN dbo.Membresia AS m
        ON m.id_cliente = c.id_cliente
       AND m.id_plan = p.id_plan
       AND m.fecha_inicio = ejemplo.fecha_inicio
       AND m.fecha_fin = ejemplo.fecha_fin
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.Pago AS existente
        WHERE existente.id_membresia = m.id_membresia
          AND existente.fecha_pago = ejemplo.fecha_pago
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

SELECT id_plan, nombre_plan, duracion_dias, precio, estado
FROM dbo.PlanMembresia
ORDER BY id_plan;
GO

SELECT
    m.id_membresia,
    u.nombres + ' ' + u.apellidos AS cliente,
    p.nombre_plan,
    m.fecha_inicio,
    m.fecha_fin,
    m.estado AS estado_membresia,
    pg.id_pago,
    pg.monto,
    pg.metodo_pago,
    pg.estado_pago
FROM dbo.Membresia AS m
INNER JOIN dbo.Cliente AS c ON c.id_cliente = m.id_cliente
INNER JOIN dbo.Usuario AS u ON u.id_usuario = c.id_usuario
INNER JOIN dbo.PlanMembresia AS p ON p.id_plan = m.id_plan
LEFT JOIN dbo.Pago AS pg ON pg.id_membresia = m.id_membresia
ORDER BY m.id_membresia, pg.id_pago;
GO