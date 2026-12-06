/* =====================================================================================
   REVISAR TABLAS · Imperiumcross-bd
   Solo lectura (SELECT). En SSMS selecciona la consulta que quieras y pulsa F5.
   Cada consulta muestra nombres en vez de solo IDs. Usuario y Cliente van por ID (de 1 en
   adelante); los movimientos (membresías, pagos, sesiones…) van con lo más reciente primero.
   ===================================================================================== */
USE [Imperiumcross-bd];
GO

/* ===================== RESUMEN ===================== */

-- Cuántas filas tiene cada tabla
SELECT t.name AS tabla, SUM(p.rows) AS filas
FROM sys.tables t
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
GROUP BY t.name ORDER BY t.name;

/* ===================== USUARIOS Y CLIENTES ===================== */

-- Rol
SELECT id_rol, nombre_rol, descripcion_rol FROM Rol ORDER BY id_rol;

-- Usuario (sin mostrar la contraseña; solo si está cifrada)
SELECT u.id_usuario, u.nombres, u.apellidos, u.dni, u.telefono, u.correo, r.nombre_rol,
       CASE u.estado WHEN 1 THEN 'Activo' ELSE 'Inactivo' END AS estado,
       CASE WHEN u.contrasena LIKE '$2%' THEN 'Cifrada (BCrypt)' ELSE 'Texto plano' END AS contrasena,
       CASE WHEN u.foto IS NULL THEN 'No' ELSE 'Sí' END AS tiene_foto
FROM Usuario u JOIN Rol r ON r.id_rol = u.id_rol
ORDER BY u.id_usuario;   -- 1 administrador, 2 recepcionista, 3 entrenador y luego los clientes

-- Cliente
SELECT c.id_cliente, u.id_usuario, u.nombres + ' ' + u.apellidos AS cliente, u.dni, c.objetivo,
       c.fecha_nacimiento, c.fecha_registro,
       CASE c.estado WHEN 1 THEN 'Activo' ELSE 'Inactivo' END AS estado
FROM Cliente c JOIN Usuario u ON u.id_usuario = c.id_usuario
ORDER BY c.id_cliente;

/* ===================== MEMBRESÍAS Y PAGOS ===================== */

-- PlanMembresia
SELECT id_plan, nombre_plan, precio, duracion_dias, horas_entrenamiento_semana AS sesiones_semana,
       periodo_cambio_horario_dias AS cambio_horario_cada, descripcion_plan,
       CASE estado WHEN 1 THEN 'Activo' ELSE 'Inactivo' END AS estado
FROM PlanMembresia ORDER BY id_plan;

-- Membresia con su pago
SELECT m.id_membresia, u.nombres + ' ' + u.apellidos AS cliente, pm.nombre_plan,
       m.fecha_inicio, m.fecha_fin, m.estado AS estado_membresia,
       p.id_pago, p.monto, p.metodo_pago, p.estado_pago, p.codigo_operacion, p.fecha_pago
FROM Membresia m
JOIN Cliente c ON c.id_cliente = m.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
JOIN PlanMembresia pm ON pm.id_plan = m.id_plan
LEFT JOIN Pago p ON p.id_membresia = m.id_membresia
ORDER BY m.id_membresia DESC;

-- Pago
SELECT p.id_pago, p.id_membresia, u.nombres + ' ' + u.apellidos AS cliente, p.fecha_pago,
       p.monto, p.metodo_pago, p.tipo_pago, p.estado_pago, p.codigo_operacion
FROM Pago p
JOIN Membresia m ON m.id_membresia = p.id_membresia
JOIN Cliente c ON c.id_cliente = m.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
ORDER BY p.id_pago DESC;

-- HorarioPendiente (horarios de inscripciones en efectivo que esperan el pago)
SELECT h.id_horario_pendiente, u.nombres + ' ' + u.apellidos AS cliente, h.id_membresia,
       h.dia_semana, h.hora_inicio, h.fecha_registro
FROM HorarioPendiente h
JOIN Membresia m ON m.id_membresia = h.id_membresia
JOIN Cliente c ON c.id_cliente = m.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
ORDER BY h.id_horario_pendiente DESC;

/* ===================== HORARIOS Y RESERVAS ===================== */
-- dia_semana: 1 lunes, 2 martes, 3 miércoles, 4 jueves, 5 viernes, 6 sábado

-- HorarioEntrenador (turnos)
SELECT h.id_horario, u.nombres + ' ' + u.apellidos AS entrenador, h.dia_semana,
       h.hora_inicio, h.hora_fin, CASE h.estado WHEN 1 THEN 'Activo' ELSE 'Inactivo' END AS estado
FROM HorarioEntrenador h JOIN Usuario u ON u.id_usuario = h.id_entrenador
ORDER BY u.nombres, h.dia_semana, h.hora_inicio;

-- ReservaEntrenamiento (horario semanal de cada cliente)
SELECT r.id_reserva, cu.nombres + ' ' + cu.apellidos AS cliente, en.nombres + ' ' + en.apellidos AS entrenador,
       r.id_membresia, r.dia_semana, r.hora_inicio, r.fecha_inicio, r.fecha_fin, r.estado,
       r.fecha_ultimo_cambio, r.fecha_creacion
FROM ReservaEntrenamiento r
JOIN Cliente c ON c.id_cliente = r.id_cliente JOIN Usuario cu ON cu.id_usuario = c.id_usuario
JOIN Usuario en ON en.id_usuario = r.id_entrenador
ORDER BY r.id_reserva DESC;

-- SesionEntrenamiento (cada fecha concreta de entrenamiento)
SELECT s.id_sesion, s.id_reserva, cu.nombres + ' ' + cu.apellidos AS cliente, en.nombres AS entrenador,
       s.fecha_sesion, s.hora_inicio, s.estado
FROM SesionEntrenamiento s
JOIN Cliente c ON c.id_cliente = s.id_cliente JOIN Usuario cu ON cu.id_usuario = c.id_usuario
JOIN Usuario en ON en.id_usuario = s.id_entrenador
ORDER BY s.fecha_sesion, s.hora_inicio;

-- Agenda de la próxima semana
SELECT s.fecha_sesion, s.hora_inicio, cu.nombres + ' ' + cu.apellidos AS cliente, en.nombres AS entrenador
FROM SesionEntrenamiento s
JOIN Cliente c ON c.id_cliente = s.id_cliente JOIN Usuario cu ON cu.id_usuario = c.id_usuario
JOIN Usuario en ON en.id_usuario = s.id_entrenador
WHERE s.estado = 'Reservada' AND s.fecha_sesion BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, 7, CAST(GETDATE() AS DATE))
ORDER BY s.fecha_sesion, s.hora_inicio;

/* ===================== ENTRENAMIENTO ===================== */

-- Ejercicio
SELECT id_ejercicio, nombre_ejercicio, grupo_muscular, dificultad, descripcion_ejercicio, indicaciones,
       CASE WHEN imagen IS NULL THEN 'No' ELSE 'Sí' END AS tiene_imagen,
       CASE estado WHEN 1 THEN 'Activo' ELSE 'Inactivo' END AS estado
FROM Ejercicio ORDER BY id_ejercicio DESC;

-- Rutina
SELECT id_rutina, nombre_rutina, objetivo, nivel, descripcion_rutina, fecha_creacion,
       CASE estado WHEN 1 THEN 'Activa' ELSE 'Inactiva' END AS estado
FROM Rutina ORDER BY id_rutina DESC;

-- DetalleRutina (ejercicios de cada rutina)
SELECT ru.nombre_rutina, d.orden, e.nombre_ejercicio, d.series, d.repeticiones,
       d.tiempo AS tiempo_seg, d.descanso AS descanso_seg
FROM DetalleRutina d
JOIN Rutina ru ON ru.id_rutina = d.id_rutina JOIN Ejercicio e ON e.id_ejercicio = d.id_ejercicio
ORDER BY ru.id_rutina, d.orden;

-- AsignacionRutina (qué rutina y entrenador tiene cada cliente)
SELECT a.id_asignacion, cu.nombres + ' ' + cu.apellidos AS cliente, ru.nombre_rutina,
       en.nombres + ' ' + en.apellidos AS entrenador, a.fecha_asignacion,
       CASE a.estado WHEN 1 THEN 'Vigente' ELSE 'Anterior' END AS estado
FROM AsignacionRutina a
JOIN Cliente c ON c.id_cliente = a.id_cliente JOIN Usuario cu ON cu.id_usuario = c.id_usuario
JOIN Rutina ru ON ru.id_rutina = a.id_rutina
LEFT JOIN Usuario en ON en.id_usuario = a.id_entrenador
ORDER BY a.id_asignacion DESC;

-- NotaSeguimiento
SELECT n.id_nota, cu.nombres + ' ' + cu.apellidos AS cliente, en.nombres AS entrenador,
       n.fecha, n.nota, n.fecha_registro
FROM NotaSeguimiento n
JOIN Cliente c ON c.id_cliente = n.id_cliente JOIN Usuario cu ON cu.id_usuario = c.id_usuario
JOIN Usuario en ON en.id_usuario = n.id_entrenador
ORDER BY n.id_nota DESC;

-- Asistencia
SELECT a.id_asistencia, u.nombres + ' ' + u.apellidos AS cliente, a.fecha_hora, a.tipo_registro
FROM Asistencia a
JOIN Cliente c ON c.id_cliente = a.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
ORDER BY a.fecha_hora DESC;

/* ===================== PRODUCTOS Y VENTAS ===================== */

-- Producto con su inventario
SELECT p.id_producto, p.nombre_producto, p.categoria, p.precio, i.stock, i.stock_minimo,
       CASE WHEN i.stock <= i.stock_minimo THEN 'Reponer' ELSE 'OK' END AS alerta_stock,
       CASE p.estado WHEN 1 THEN 'Activo' ELSE 'Inactivo' END AS estado, i.fecha_actualizacion
FROM Producto p LEFT JOIN Inventario i ON i.id_producto = p.id_producto
ORDER BY p.id_producto DESC;

-- Venta con boleta y quién cobró
SELECT v.id_venta, v.fecha_venta, v.total, v.metodo_pago, u.nombres + ' ' + u.apellidos AS cobro,
       b.serie + '-' + RIGHT('00000000' + CAST(b.numero AS VARCHAR(8)), 8) AS boleta, b.subtotal, b.total AS total_boleta
FROM Venta v
JOIN Usuario u ON u.id_usuario = v.id_usuario
LEFT JOIN Boleta b ON b.id_venta = v.id_venta
ORDER BY v.id_venta DESC;

-- DetalleVenta
SELECT d.id_detalle_venta, d.id_venta, p.nombre_producto, d.cantidad, d.precio_unitario, d.subtotal
FROM DetalleVenta d JOIN Producto p ON p.id_producto = d.id_producto
ORDER BY d.id_detalle_venta DESC;

/* ===================== NUTRICIÓN ===================== */

-- RegistroComida
SELECT r.id_registro_comida, u.nombres + ' ' + u.apellidos AS cliente, r.nombre_plato, r.porcion,
       r.calorias, r.proteinas_g, r.carbohidratos_g, r.grasas_g, r.estado, r.proveedor_ia,
       r.fecha_analisis, r.fecha_registro
FROM RegistroComida r
JOIN Cliente c ON c.id_cliente = r.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
ORDER BY r.id_registro_comida DESC;

-- IngredienteComida
SELECT i.id_registro_comida, r.nombre_plato, i.orden, i.nombre, i.porcion, i.calorias
FROM IngredienteComida i JOIN RegistroComida r ON r.id_registro_comida = i.id_registro_comida
ORDER BY i.id_registro_comida DESC, i.orden;

/* ===================== ACCESO ===================== */

-- RecuperacionContrasena (enlaces de "Olvidé mi contraseña"; el token nunca se guarda, solo su hash)
SELECT rc.id_recuperacion, u.correo, rc.creado, rc.expira,
       CASE WHEN rc.usado = 1 THEN 'Usado / anulado'
            WHEN rc.expira < SYSDATETIME() THEN 'Vencido'
            ELSE 'Vigente' END AS estado
FROM RecuperacionContrasena rc JOIN Usuario u ON u.id_usuario = rc.id_usuario
ORDER BY rc.id_recuperacion DESC;

/* ===================== CONTROLES DE COHERENCIA ===================== */
-- Cada consulta debería devolver 0 filas. Si alguna devuelve filas, hay algo que revisar.

-- Membresías Activas sin pago Pagado
SELECT m.id_membresia, m.estado, p.estado_pago FROM Membresia m
LEFT JOIN Pago p ON p.id_membresia = m.id_membresia
WHERE m.estado IN ('Activa', 'Programada') AND ISNULL(p.estado_pago, '') <> 'Pagado';

-- Reservas activas de clientes inactivos
SELECT r.id_reserva, r.id_cliente FROM ReservaEntrenamiento r
JOIN Cliente c ON c.id_cliente = r.id_cliente
WHERE r.estado = 'Activa' AND c.estado = 0;

-- Dos sesiones del mismo entrenador a la misma hora
SELECT id_entrenador, fecha_sesion, hora_inicio, COUNT(*) AS sesiones
FROM SesionEntrenamiento WHERE estado = 'Reservada'
GROUP BY id_entrenador, fecha_sesion, hora_inicio HAVING COUNT(*) > 1;

-- Horarios pendientes de membresías que ya no están pendientes
SELECT h.id_horario_pendiente, m.estado FROM HorarioPendiente h
JOIN Membresia m ON m.id_membresia = h.id_membresia WHERE m.estado <> 'Pendiente';

-- Stock negativo
SELECT p.nombre_producto, i.stock FROM Inventario i
JOIN Producto p ON p.id_producto = i.id_producto WHERE i.stock < 0;

-- Clientes activos sin rutina vigente
SELECT c.id_cliente, u.nombres + ' ' + u.apellidos AS cliente FROM Cliente c
JOIN Usuario u ON u.id_usuario = c.id_usuario
WHERE c.estado = 1 AND NOT EXISTS (SELECT 1 FROM AsignacionRutina a WHERE a.id_cliente = c.id_cliente AND a.estado = 1);
GO
