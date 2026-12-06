USE [Imperiumcross-bd];
GO

SELECT
    u.id_usuario,
    u.nombres,
    u.apellidos,
    u.dni,
    u.correo,
    r.id_rol,
    r.nombre_rol AS rol
FROM Usuario u
INNER JOIN Rol r
    ON u.id_rol = r.id_rol;
GO

SELECT
    c.id_cliente,
    u.id_usuario,
    u.nombres,
    u.apellidos,
    c.fecha_nacimiento
FROM Cliente c
INNER JOIN Usuario u
    ON c.id_usuario = u.id_usuario;
GO

SELECT
    m.id_membresia,
    u.nombres + ' ' + u.apellidos AS cliente,
    p.nombre_plan,
    m.fecha_inicio,
    m.fecha_fin,
    m.estado
FROM Membresia m
INNER JOIN Cliente c
    ON m.id_cliente = c.id_cliente
INNER JOIN Usuario u
    ON c.id_usuario = u.id_usuario
INNER JOIN PlanMembresia p
    ON m.id_plan = p.id_plan;
GO

SELECT
    v.id_venta,
    u.nombres + ' ' + u.apellidos AS registrado_por,
    c.id_cliente,
    v.total,
    v.metodo_pago
FROM Venta v
INNER JOIN Usuario u
    ON v.id_usuario = u.id_usuario
LEFT JOIN Cliente c
    ON v.id_cliente = c.id_cliente;
GO

SELECT * FROM Rol;
GO

SELECT * FROM PlanMembresia;
GO

SELECT * FROM Ejercicio;
GO

SELECT * FROM Rutina;
GO

SELECT * FROM Producto;
GO

SELECT * FROM Boleta;
GO

-- Referencias de membresías a planes antiguos o inactivos.
SELECT
    p.id_plan,
    p.nombre_plan,
    p.estado AS plan_activo,
    COUNT(m.id_membresia) AS cantidad_membresias
FROM dbo.PlanMembresia AS p
LEFT JOIN dbo.Membresia AS m
    ON m.id_plan = p.id_plan
WHERE p.nombre_plan NOT IN ('Plan Básico', 'Plan Premium', 'Plan Pro')
GROUP BY p.id_plan, p.nombre_plan, p.estado
ORDER BY p.id_plan;
GO

-- Membresías repetidas para el mismo cliente, plan y periodo.
SELECT
    m.id_cliente,
    p.nombre_plan,
    m.fecha_inicio,
    m.fecha_fin,
    COUNT(*) AS cantidad,
    STRING_AGG(CONVERT(varchar(12), m.id_membresia), ', ') AS ids_membresia
FROM dbo.Membresia AS m
INNER JOIN dbo.PlanMembresia AS p
    ON p.id_plan = m.id_plan
GROUP BY m.id_cliente, p.nombre_plan, m.fecha_inicio, m.fecha_fin
HAVING COUNT(*) > 1
ORDER BY m.id_cliente, m.fecha_inicio;
GO

-- Pagos repetidos con los mismos datos para una membresía.
SELECT
    p.id_membresia,
    p.fecha_pago,
    p.monto,
    p.metodo_pago,
    p.tipo_pago,
    p.estado_pago,
    COUNT(*) AS cantidad,
    STRING_AGG(CONVERT(varchar(12), p.id_pago), ', ') AS ids_pago
FROM dbo.Pago AS p
GROUP BY
    p.id_membresia,
    p.fecha_pago,
    p.monto,
    p.metodo_pago,
    p.tipo_pago,
    p.estado_pago
HAVING COUNT(*) > 1
ORDER BY p.id_membresia, p.fecha_pago;
GO

-- Revisar todos los pagos y membresías de Melani y Juan antes de depurar duplicados.
SELECT
    m.id_membresia,
    u.nombres + ' ' + u.apellidos AS cliente,
    p.nombre_plan,
    m.fecha_inicio,
    m.fecha_fin,
    m.estado AS estado_membresia,
    pg.id_pago,
    pg.fecha_pago,
    pg.monto,
    pg.metodo_pago,
    pg.estado_pago
FROM dbo.Membresia AS m
INNER JOIN dbo.Cliente AS c
    ON c.id_cliente = m.id_cliente
INNER JOIN dbo.Usuario AS u
    ON u.id_usuario = c.id_usuario
INNER JOIN dbo.PlanMembresia AS p
    ON p.id_plan = m.id_plan
LEFT JOIN dbo.Pago AS pg
    ON pg.id_membresia = m.id_membresia
WHERE m.id_cliente IN (1, 2)
ORDER BY m.id_cliente, m.fecha_inicio, m.id_membresia, pg.fecha_pago;
GO