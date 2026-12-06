/* =====================================================================================
   PRUEBAS MANUALES · CONSULTAS DE VERIFICACIÓN
   Acompaña a docs/GUIA-PRUEBAS-MANUALES.md (proyecto imperium-cross).
   Uso en SSMS: selecciona SOLO el bloque del paso que acabas de hacer y pulsa F5.
   Todas son de lectura (SELECT): no modifican nada.
   ===================================================================================== */
USE [Imperiumcross-bd];
GO

/* ---------- 0. Estado inicial: cuántas filas tiene cada tabla (anótalo para comparar) ---------- */
SELECT t.name AS tabla, SUM(p.rows) AS filas
FROM sys.tables t
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY t.name;

/* ---------- 1. Inscripción web con Yape (Valeria Torres Quispe) ---------- */
DECLARE @dni1 CHAR(8) = '45672318';
SELECT u.id_usuario, u.nombres, u.apellidos, u.correo, r.nombre_rol, u.estado,
       LEFT(u.contrasena, 4) AS inicio_hash   -- debe empezar con $2a$ (cifrada)
FROM Usuario u JOIN Rol r ON r.id_rol = u.id_rol WHERE u.dni = @dni1;
SELECT c.id_cliente, c.objetivo, ru.nombre_rutina, ar.estado AS asignacion_activa
FROM Cliente c JOIN Usuario u ON u.id_usuario = c.id_usuario
LEFT JOIN AsignacionRutina ar ON ar.id_cliente = c.id_cliente AND ar.estado = 1
LEFT JOIN Rutina ru ON ru.id_rutina = ar.id_rutina
WHERE u.dni = @dni1;
SELECT m.id_membresia, pm.nombre_plan, m.fecha_inicio, m.fecha_fin, m.estado AS membresia,
       p.monto, p.metodo_pago, p.estado_pago, p.codigo_operacion
FROM Membresia m JOIN PlanMembresia pm ON pm.id_plan = m.id_plan
JOIN Pago p ON p.id_membresia = m.id_membresia
JOIN Cliente c ON c.id_cliente = m.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
WHERE u.dni = @dni1;
SELECT r.id_reserva, r.dia_semana, r.hora_inicio, e.nombres AS entrenador, r.estado,
       (SELECT COUNT(*) FROM SesionEntrenamiento s WHERE s.id_reserva = r.id_reserva AND s.estado = 'Reservada') AS sesiones
FROM ReservaEntrenamiento r JOIN Usuario e ON e.id_usuario = r.id_entrenador
JOIN Cliente c ON c.id_cliente = r.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
WHERE u.dni = @dni1;
GO

/* ---------- 2. Inscripción en efectivo (Jorge Luis Huamán Rojas) ---------- */
/* 2A: justo después de inscribirse (antes de que recepción confirme) */
DECLARE @dni2 CHAR(8) = '71836429';
SELECT m.id_membresia, m.estado AS membresia, p.estado_pago, p.metodo_pago, p.codigo_operacion
FROM Membresia m JOIN Pago p ON p.id_membresia = m.id_membresia
JOIN Cliente c ON c.id_cliente = m.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
WHERE u.dni = @dni2;
SELECT h.dia_semana, h.hora_inicio, h.fecha_registro          -- debe haber 1 fila (viernes 20:00)
FROM HorarioPendiente h JOIN Membresia m ON m.id_membresia = h.id_membresia
JOIN Cliente c ON c.id_cliente = m.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
WHERE u.dni = @dni2;
SELECT COUNT(*) AS reservas_aun_no_deben_existir
FROM ReservaEntrenamiento r JOIN Cliente c ON c.id_cliente = r.id_cliente
JOIN Usuario u ON u.id_usuario = c.id_usuario WHERE u.dni = @dni2;
GO
/* 2B: después de "Confirmar pago" en Recepción → Membresías y pagos */
DECLARE @dni2 CHAR(8) = '71836429';
SELECT m.estado AS membresia, p.estado_pago,
       (SELECT COUNT(*) FROM HorarioPendiente h WHERE h.id_membresia = m.id_membresia) AS pendientes_deben_ser_0,
       (SELECT COUNT(*) FROM ReservaEntrenamiento r WHERE r.id_membresia = m.id_membresia AND r.estado = 'Activa') AS reservas,
       (SELECT COUNT(*) FROM SesionEntrenamiento s JOIN ReservaEntrenamiento r ON r.id_reserva = s.id_reserva
         WHERE r.id_membresia = m.id_membresia AND s.estado = 'Reservada') AS sesiones
FROM Membresia m JOIN Pago p ON p.id_membresia = m.id_membresia
JOIN Cliente c ON c.id_cliente = m.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
WHERE u.dni = @dni2;
GO

/* ---------- 3. Administración crea un usuario del personal (Karen Salas Vega) ---------- */
SELECT u.id_usuario, u.nombres, u.apellidos, r.nombre_rol, u.estado, LEFT(u.contrasena, 4) AS inicio_hash
FROM Usuario u JOIN Rol r ON r.id_rol = u.id_rol WHERE u.dni = '46281937';
GO

/* ---------- 4. Administración crea un cliente (Andrés Cáceres Luna) y luego lo edita ---------- */
DECLARE @dni4 CHAR(8) = '73915264';
SELECT u.nombres, u.apellidos, u.telefono, c.id_cliente, c.objetivo, c.estado
FROM Usuario u JOIN Cliente c ON c.id_usuario = u.id_usuario WHERE u.dni = @dni4;
SELECT ar.id_asignacion, ru.nombre_rutina, ru.objetivo, ar.estado, ar.fecha_asignacion   -- tras editar el objetivo: la anterior en 0 y la nueva en 1
FROM AsignacionRutina ar JOIN Rutina ru ON ru.id_rutina = ar.id_rutina
JOIN Cliente c ON c.id_cliente = ar.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
WHERE u.dni = @dni4 ORDER BY ar.id_asignacion;
GO

/* ---------- 5 y 6. Matrículas: membresía en efectivo, confirmar pago, cambio de plan, cancelar ---------- */
DECLARE @dni5 CHAR(8) = '73915264';
SELECT m.id_membresia, pm.nombre_plan, m.fecha_inicio, m.fecha_fin, m.estado AS membresia,
       p.estado_pago, p.metodo_pago, p.monto
FROM Membresia m JOIN PlanMembresia pm ON pm.id_plan = m.id_plan
JOIN Pago p ON p.id_membresia = m.id_membresia
JOIN Cliente c ON c.id_cliente = m.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
WHERE u.dni = @dni5 ORDER BY m.id_membresia;
GO

/* ---------- 7. Membresías (planes): plan nuevo y desactivado ---------- */
SELECT id_plan, nombre_plan, precio, duracion_dias, horas_entrenamiento_semana,
       periodo_cambio_horario_dias, estado
FROM PlanMembresia ORDER BY id_plan;
GO

/* ---------- 8. Productos y venta en recepción (Creatina Monohidratada 300 g) ---------- */
SELECT p.id_producto, p.nombre_producto, p.categoria, p.precio, p.estado, i.stock, i.stock_minimo
FROM Producto p LEFT JOIN Inventario i ON i.id_producto = p.id_producto
WHERE p.nombre_producto LIKE 'Creatina%';
SELECT TOP 3 v.id_venta, v.fecha_venta, v.total, v.metodo_pago, u.nombres AS cobro,
       b.serie, b.numero, d.cantidad, d.precio_unitario, d.subtotal, pr.nombre_producto
FROM Venta v JOIN Usuario u ON u.id_usuario = v.id_usuario
JOIN DetalleVenta d ON d.id_venta = v.id_venta JOIN Producto pr ON pr.id_producto = d.id_producto
LEFT JOIN Boleta b ON b.id_venta = v.id_venta
ORDER BY v.id_venta DESC;
GO

/* ---------- 9. Asistencia de hoy ---------- */
SELECT a.id_asistencia, u.nombres, u.apellidos, a.fecha_hora, a.tipo_registro
FROM Asistencia a JOIN Cliente c ON c.id_cliente = a.id_cliente
JOIN Usuario u ON u.id_usuario = c.id_usuario
WHERE CAST(a.fecha_hora AS DATE) = CAST(GETDATE() AS DATE);
GO

/* ---------- 10. Horarios de entrenadores ---------- */
SELECT h.id_horario, u.nombres AS entrenador, h.dia_semana, h.hora_inicio, h.hora_fin, h.estado
FROM HorarioEntrenador h JOIN Usuario u ON u.id_usuario = h.id_entrenador
ORDER BY h.id_entrenador, h.dia_semana, h.hora_inicio;
GO

/* ---------- 11. Reservas de entrenamiento (todas) ---------- */
SELECT r.id_reserva, cu.nombres + ' ' + cu.apellidos AS cliente, e.nombres AS entrenador,
       r.dia_semana, r.hora_inicio, r.fecha_inicio, r.fecha_fin, r.estado,
       (SELECT COUNT(*) FROM SesionEntrenamiento s WHERE s.id_reserva = r.id_reserva AND s.estado = 'Reservada') AS sesiones_reservadas
FROM ReservaEntrenamiento r
JOIN Cliente c ON c.id_cliente = r.id_cliente JOIN Usuario cu ON cu.id_usuario = c.id_usuario
JOIN Usuario e ON e.id_usuario = r.id_entrenador
ORDER BY r.estado, r.dia_semana, r.hora_inicio;
GO

/* ---------- 12. Usuarios: Pedro sigue activo tras intentar desactivarlo ---------- */
SELECT u.nombres, u.apellidos, u.estado,
       (SELECT COUNT(*) FROM SesionEntrenamiento s WHERE s.id_entrenador = u.id_usuario
          AND s.estado = 'Reservada' AND s.fecha_sesion >= CAST(GETDATE() AS DATE)) AS sesiones_por_delante
FROM Usuario u WHERE u.correo = 'pedro.entrenador@imperiumcross.com';
GO

/* ---------- 13. Entrenador: ejercicio, rutina con intervalos y nota de seguimiento ---------- */
SELECT id_ejercicio, nombre_ejercicio, grupo_muscular, dificultad, estado
FROM Ejercicio WHERE nombre_ejercicio = 'Hip thrust con barra';
SELECT ru.id_rutina, ru.nombre_rutina, ru.objetivo, ru.nivel, ru.estado,
       e.nombre_ejercicio, d.series, d.repeticiones, d.tiempo, d.descanso, d.orden
FROM Rutina ru JOIN DetalleRutina d ON d.id_rutina = ru.id_rutina
JOIN Ejercicio e ON e.id_ejercicio = d.id_ejercicio
WHERE ru.nombre_rutina LIKE 'Gl%teos y Piernas%' ORDER BY d.orden;
SELECT n.id_nota, cu.nombres AS cliente, en.nombres AS entrenador, n.fecha, n.nota, n.fecha_registro
FROM NotaSeguimiento n JOIN Cliente c ON c.id_cliente = n.id_cliente
JOIN Usuario cu ON cu.id_usuario = c.id_usuario JOIN Usuario en ON en.id_usuario = n.id_entrenador
ORDER BY n.id_nota DESC;
GO

/* ---------- 14. Portal del socio: renovación y nutrición (Valeria) ---------- */
DECLARE @dni14 CHAR(8) = '45672318';
SELECT m.id_membresia, m.fecha_inicio, m.fecha_fin, m.estado, p.estado_pago, p.codigo_operacion
FROM Membresia m JOIN Pago p ON p.id_membresia = m.id_membresia
JOIN Cliente c ON c.id_cliente = m.id_cliente JOIN Usuario u ON u.id_usuario = c.id_usuario
WHERE u.dni = @dni14 ORDER BY m.id_membresia;
SELECT r.id_registro_comida, r.nombre_plato, r.calorias, r.estado, r.fecha_registro,
       (SELECT COUNT(*) FROM IngredienteComida i WHERE i.id_registro_comida = r.id_registro_comida) AS ingredientes
FROM RegistroComida r JOIN Cliente c ON c.id_cliente = r.id_cliente
JOIN Usuario u ON u.id_usuario = c.id_usuario WHERE u.dni = @dni14
ORDER BY r.id_registro_comida DESC;
GO

/* ---------- 15. Olvidé mi contraseña ---------- */
SELECT TOP 5 rc.id_recuperacion, u.correo, LEN(rc.token_hash) AS largo_hash_64,
       rc.creado, rc.expira, rc.usado
FROM RecuperacionContrasena rc JOIN Usuario u ON u.id_usuario = rc.id_usuario
ORDER BY rc.id_recuperacion DESC;
GO

/* ---------- 16. Desactivar cliente: agenda liberada (Andrés) ---------- */
DECLARE @dni16 CHAR(8) = '73915264';
SELECT c.estado AS cliente, u.estado AS usuario,
       (SELECT COUNT(*) FROM ReservaEntrenamiento r WHERE r.id_cliente = c.id_cliente AND r.estado = 'Activa') AS reservas_activas,
       (SELECT COUNT(*) FROM SesionEntrenamiento s WHERE s.id_cliente = c.id_cliente AND s.estado = 'Reservada') AS sesiones_reservadas,
       (SELECT COUNT(*) FROM AsignacionRutina a WHERE a.id_cliente = c.id_cliente AND a.estado = 1) AS rutinas_activas
FROM Cliente c JOIN Usuario u ON u.id_usuario = c.id_usuario WHERE u.dni = @dni16;
GO

/* ---------- 17. Dashboard: ingresos por mes (deben coincidir con el gráfico del admin) ---------- */
SELECT anio, mes, SUM(total) AS ingresos
FROM (
    SELECT YEAR(fecha_pago) AS anio, MONTH(fecha_pago) AS mes, monto AS total FROM Pago WHERE estado_pago = 'Pagado'
    UNION ALL
    SELECT YEAR(fecha_venta), MONTH(fecha_venta), total FROM Venta
) x
GROUP BY anio, mes ORDER BY anio, mes;
GO
