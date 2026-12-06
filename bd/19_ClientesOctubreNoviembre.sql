/* =====================================================================================
   19 · CLIENTES DE OCTUBRE (10) Y NOVIEMBRE (5) CON SU HISTORIAL
   Los clientes se crearon antes con la API de Administración (contraseña cifrada y rutina
   según su objetivo). Este script agrega, con las fechas reales de octubre y noviembre:
   fecha de registro, membresía, pago con Yape o tarjeta (nunca efectivo), horarios con el
   entrenador, sesiones (pasadas = Completada, futuras = Reservada) y su asistencia.
   ===================================================================================== */
USE [Imperiumcross-bd];
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRAN;
DECLARE @c INT, @m INT, @r INT;


-- Camila Rojas · Plan Premium · Yape · 2026-10-01 → 2026-10-31 (Vencida)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '70418263');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 70418263.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-10-01' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-10-01' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 5, '2026-10-01', '2026-10-31', 'Vencida');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-10-01 09:12:00', precio, 'Yape', 'Membresia', 'Pagado', '337791' FROM dbo.PlanMembresia WHERE id_plan = 5;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '10:00', '2026-10-01', '2026-10-31', 'Activa', '2026-10-01', '2026-10-01 09:12:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-05', '10:00', 'Completada', '2026-10-01 09:12:00'),
  (@r, @c, 3, '2026-10-12', '10:00', 'Completada', '2026-10-01 09:12:00'),
  (@r, @c, 3, '2026-10-19', '10:00', 'Completada', '2026-10-01 09:12:00'),
  (@r, @c, 3, '2026-10-26', '10:00', 'Completada', '2026-10-01 09:12:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-05 09:54:00', 'Entrada'),
  (@c, '2026-10-12 09:47:00', 'Entrada'),
  (@c, '2026-10-19 09:57:00', 'Entrada'),
  (@c, '2026-10-26 09:57:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 3, '06:00', '2026-10-01', '2026-10-31', 'Activa', '2026-10-01', '2026-10-01 09:12:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-07', '06:00', 'Completada', '2026-10-01 09:12:00'),
  (@r, @c, 3, '2026-10-14', '06:00', 'Completada', '2026-10-01 09:12:00'),
  (@r, @c, 3, '2026-10-21', '06:00', 'Completada', '2026-10-01 09:12:00'),
  (@r, @c, 3, '2026-10-28', '06:00', 'Completada', '2026-10-01 09:12:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-07 05:53:00', 'Entrada'),
  (@c, '2026-10-14 05:54:00', 'Entrada'),
  (@c, '2026-10-21 05:47:00', 'Entrada'),
  (@c, '2026-10-28 05:56:00', 'Entrada');

-- Mateo Flores · Plan Básico · Tarjeta · 2026-10-03 → 2026-11-02 (Vencida)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '72936481');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 72936481.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-10-03' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-10-03' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 4, '2026-10-03', '2026-11-02', 'Vencida');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-10-03 18:40:00', precio, 'Tarjeta', 'Membresia', 'Pagado', '619347' FROM dbo.PlanMembresia WHERE id_plan = 4;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '17:00', '2026-10-03', '2026-11-02', 'Activa', '2026-10-03', '2026-10-03 18:40:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-05', '17:00', 'Completada', '2026-10-03 18:40:00'),
  (@r, @c, 3, '2026-10-12', '17:00', 'Completada', '2026-10-03 18:40:00'),
  (@r, @c, 3, '2026-10-19', '17:00', 'Completada', '2026-10-03 18:40:00'),
  (@r, @c, 3, '2026-10-26', '17:00', 'Completada', '2026-10-03 18:40:00'),
  (@r, @c, 3, '2026-11-02', '17:00', 'Completada', '2026-10-03 18:40:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-05 16:49:00', 'Entrada'),
  (@c, '2026-10-12 16:50:00', 'Entrada'),
  (@c, '2026-10-19 16:45:00', 'Entrada'),
  (@c, '2026-10-26 16:56:00', 'Entrada'),
  (@c, '2026-11-02 16:53:00', 'Entrada');

-- Valentina Castillo · Plan Pro · Tarjeta · 2026-10-06 → 2026-11-05 (Vencida)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '71250394');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 71250394.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-10-06' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-10-06' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 6, '2026-10-06', '2026-11-05', 'Vencida');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-10-06 07:25:00', precio, 'Tarjeta', 'Membresia', 'Pagado', '346754' FROM dbo.PlanMembresia WHERE id_plan = 6;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 3, '07:00', '2026-10-06', '2026-11-05', 'Activa', '2026-10-06', '2026-10-06 07:25:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-07', '07:00', 'Completada', '2026-10-06 07:25:00'),
  (@r, @c, 3, '2026-10-14', '07:00', 'Completada', '2026-10-06 07:25:00'),
  (@r, @c, 3, '2026-10-21', '07:00', 'Completada', '2026-10-06 07:25:00'),
  (@r, @c, 3, '2026-10-28', '07:00', 'Completada', '2026-10-06 07:25:00'),
  (@r, @c, 3, '2026-11-04', '07:00', 'Completada', '2026-10-06 07:25:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-07 06:58:00', 'Entrada'),
  (@c, '2026-10-14 06:47:00', 'Entrada'),
  (@c, '2026-10-21 06:57:00', 'Entrada'),
  (@c, '2026-10-28 06:56:00', 'Entrada'),
  (@c, '2026-11-04 06:52:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 5, '17:00', '2026-10-06', '2026-11-05', 'Activa', '2026-10-06', '2026-10-06 07:25:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-09', '17:00', 'Completada', '2026-10-06 07:25:00'),
  (@r, @c, 3, '2026-10-16', '17:00', 'Completada', '2026-10-06 07:25:00'),
  (@r, @c, 3, '2026-10-23', '17:00', 'Completada', '2026-10-06 07:25:00'),
  (@r, @c, 3, '2026-10-30', '17:00', 'Completada', '2026-10-06 07:25:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-09 16:53:00', 'Entrada'),
  (@c, '2026-10-16 16:54:00', 'Entrada'),
  (@c, '2026-10-23 16:53:00', 'Entrada'),
  (@c, '2026-10-30 16:56:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '11:00', '2026-10-06', '2026-11-05', 'Activa', '2026-10-06', '2026-10-06 07:25:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-12', '11:00', 'Completada', '2026-10-06 07:25:00'),
  (@r, @c, 3, '2026-10-19', '11:00', 'Completada', '2026-10-06 07:25:00'),
  (@r, @c, 3, '2026-10-26', '11:00', 'Completada', '2026-10-06 07:25:00'),
  (@r, @c, 3, '2026-11-02', '11:00', 'Completada', '2026-10-06 07:25:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-12 10:46:00', 'Entrada'),
  (@c, '2026-10-19 10:58:00', 'Entrada'),
  (@c, '2026-10-26 10:53:00', 'Entrada'),
  (@c, '2026-11-02 10:46:00', 'Entrada');

-- Sebastián Vargas · Plan Premium · Yape · 2026-10-09 → 2026-11-08 (Vencida)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '73508126');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 73508126.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-10-09' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-10-09' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 5, '2026-10-09', '2026-11-08', 'Vencida');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-10-09 19:05:00', precio, 'Yape', 'Membresia', 'Pagado', '119384' FROM dbo.PlanMembresia WHERE id_plan = 5;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 5, '19:00', '2026-10-09', '2026-11-08', 'Activa', '2026-10-09', '2026-10-09 19:05:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-16', '19:00', 'Completada', '2026-10-09 19:05:00'),
  (@r, @c, 3, '2026-10-23', '19:00', 'Completada', '2026-10-09 19:05:00'),
  (@r, @c, 3, '2026-10-30', '19:00', 'Completada', '2026-10-09 19:05:00'),
  (@r, @c, 3, '2026-11-06', '19:00', 'Completada', '2026-10-09 19:05:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-16 18:56:00', 'Entrada'),
  (@c, '2026-10-23 18:46:00', 'Entrada'),
  (@c, '2026-10-30 18:50:00', 'Entrada'),
  (@c, '2026-11-06 18:55:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '12:00', '2026-10-09', '2026-11-08', 'Activa', '2026-10-09', '2026-10-09 19:05:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-12', '12:00', 'Completada', '2026-10-09 19:05:00'),
  (@r, @c, 3, '2026-10-19', '12:00', 'Completada', '2026-10-09 19:05:00'),
  (@r, @c, 3, '2026-10-26', '12:00', 'Completada', '2026-10-09 19:05:00'),
  (@r, @c, 3, '2026-11-02', '12:00', 'Completada', '2026-10-09 19:05:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-12 11:48:00', 'Entrada'),
  (@c, '2026-10-19 11:51:00', 'Entrada'),
  (@c, '2026-10-26 11:53:00', 'Entrada'),
  (@c, '2026-11-02 11:51:00', 'Entrada');

-- Andrea Mendoza · Plan Básico · Yape · 2026-10-13 → 2026-11-12 (Vencida)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '70835219');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 70835219.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-10-13' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-10-13' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 4, '2026-10-13', '2026-11-12', 'Vencida');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-10-13 10:48:00', precio, 'Yape', 'Membresia', 'Pagado', '207369' FROM dbo.PlanMembresia WHERE id_plan = 4;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '14:00', '2026-10-13', '2026-11-12', 'Activa', '2026-10-13', '2026-10-13 10:48:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-19', '14:00', 'Completada', '2026-10-13 10:48:00'),
  (@r, @c, 3, '2026-10-26', '14:00', 'Completada', '2026-10-13 10:48:00'),
  (@r, @c, 3, '2026-11-02', '14:00', 'Completada', '2026-10-13 10:48:00'),
  (@r, @c, 3, '2026-11-09', '14:00', 'Completada', '2026-10-13 10:48:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-19 13:54:00', 'Entrada'),
  (@c, '2026-10-26 13:50:00', 'Entrada'),
  (@c, '2026-11-02 13:55:00', 'Entrada'),
  (@c, '2026-11-09 13:54:00', 'Entrada');

-- Rodrigo Salazar · Plan Pro · Tarjeta · 2026-10-16 → 2026-11-15 (Vencida)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '72164903');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 72164903.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-10-16' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-10-16' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 6, '2026-10-16', '2026-11-15', 'Vencida');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-10-16 17:30:00', precio, 'Tarjeta', 'Membresia', 'Pagado', '843441' FROM dbo.PlanMembresia WHERE id_plan = 6;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '21:00', '2026-10-16', '2026-11-15', 'Activa', '2026-10-16', '2026-10-16 17:30:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-19', '21:00', 'Completada', '2026-10-16 17:30:00'),
  (@r, @c, 3, '2026-10-26', '21:00', 'Completada', '2026-10-16 17:30:00'),
  (@r, @c, 3, '2026-11-02', '21:00', 'Completada', '2026-10-16 17:30:00'),
  (@r, @c, 3, '2026-11-09', '21:00', 'Completada', '2026-10-16 17:30:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-19 20:55:00', 'Entrada'),
  (@c, '2026-10-26 20:58:00', 'Entrada'),
  (@c, '2026-11-02 20:51:00', 'Entrada'),
  (@c, '2026-11-09 20:47:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 3, '08:00', '2026-10-16', '2026-11-15', 'Activa', '2026-10-16', '2026-10-16 17:30:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-21', '08:00', 'Completada', '2026-10-16 17:30:00'),
  (@r, @c, 3, '2026-10-28', '08:00', 'Completada', '2026-10-16 17:30:00'),
  (@r, @c, 3, '2026-11-04', '08:00', 'Completada', '2026-10-16 17:30:00'),
  (@r, @c, 3, '2026-11-11', '08:00', 'Completada', '2026-10-16 17:30:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-21 07:55:00', 'Entrada'),
  (@c, '2026-10-28 07:49:00', 'Entrada'),
  (@c, '2026-11-04 07:47:00', 'Entrada'),
  (@c, '2026-11-11 07:54:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 5, '18:00', '2026-10-16', '2026-11-15', 'Activa', '2026-10-16', '2026-10-16 17:30:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-16', '18:00', 'Completada', '2026-10-16 17:30:00'),
  (@r, @c, 3, '2026-10-23', '18:00', 'Completada', '2026-10-16 17:30:00'),
  (@r, @c, 3, '2026-10-30', '18:00', 'Completada', '2026-10-16 17:30:00'),
  (@r, @c, 3, '2026-11-06', '18:00', 'Completada', '2026-10-16 17:30:00'),
  (@r, @c, 3, '2026-11-13', '18:00', 'Completada', '2026-10-16 17:30:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-16 17:47:00', 'Entrada'),
  (@c, '2026-10-23 17:46:00', 'Entrada'),
  (@c, '2026-10-30 17:52:00', 'Entrada'),
  (@c, '2026-11-06 17:52:00', 'Entrada'),
  (@c, '2026-11-13 17:55:00', 'Entrada');

-- Fernanda Gutiérrez · Plan Premium · Tarjeta · 2026-10-20 → 2026-11-19 (Vencida)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '71693047');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 71693047.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-10-20' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-10-20' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 5, '2026-10-20', '2026-11-19', 'Vencida');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-10-20 08:15:00', precio, 'Tarjeta', 'Membresia', 'Pagado', '522601' FROM dbo.PlanMembresia WHERE id_plan = 5;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 3, '11:00', '2026-10-20', '2026-11-19', 'Activa', '2026-10-20', '2026-10-20 08:15:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-21', '11:00', 'Completada', '2026-10-20 08:15:00'),
  (@r, @c, 3, '2026-10-28', '11:00', 'Completada', '2026-10-20 08:15:00'),
  (@r, @c, 3, '2026-11-04', '11:00', 'Completada', '2026-10-20 08:15:00'),
  (@r, @c, 3, '2026-11-11', '11:00', 'Completada', '2026-10-20 08:15:00'),
  (@r, @c, 3, '2026-11-18', '11:00', 'Completada', '2026-10-20 08:15:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-21 10:58:00', 'Entrada'),
  (@c, '2026-10-28 10:50:00', 'Entrada'),
  (@c, '2026-11-04 10:50:00', 'Entrada'),
  (@c, '2026-11-11 10:50:00', 'Entrada'),
  (@c, '2026-11-18 10:50:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 5, '20:00', '2026-10-20', '2026-11-19', 'Activa', '2026-10-20', '2026-10-20 08:15:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-23', '20:00', 'Completada', '2026-10-20 08:15:00'),
  (@r, @c, 3, '2026-10-30', '20:00', 'Completada', '2026-10-20 08:15:00'),
  (@r, @c, 3, '2026-11-06', '20:00', 'Completada', '2026-10-20 08:15:00'),
  (@r, @c, 3, '2026-11-13', '20:00', 'Completada', '2026-10-20 08:15:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-23 19:52:00', 'Entrada'),
  (@c, '2026-10-30 19:48:00', 'Entrada'),
  (@c, '2026-11-06 19:56:00', 'Entrada'),
  (@c, '2026-11-13 19:54:00', 'Entrada');

-- Joaquín Huamán · Plan Básico · Yape · 2026-10-23 → 2026-11-22 (Vencida)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '74027158');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 74027158.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-10-23' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-10-23' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 4, '2026-10-23', '2026-11-22', 'Vencida');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-10-23 20:02:00', precio, 'Yape', 'Membresia', 'Pagado', '510843' FROM dbo.PlanMembresia WHERE id_plan = 4;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '13:00', '2026-10-23', '2026-11-22', 'Activa', '2026-10-23', '2026-10-23 20:02:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-26', '13:00', 'Completada', '2026-10-23 20:02:00'),
  (@r, @c, 3, '2026-11-02', '13:00', 'Completada', '2026-10-23 20:02:00'),
  (@r, @c, 3, '2026-11-09', '13:00', 'Completada', '2026-10-23 20:02:00'),
  (@r, @c, 3, '2026-11-16', '13:00', 'Completada', '2026-10-23 20:02:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-26 12:53:00', 'Entrada'),
  (@c, '2026-11-02 12:47:00', 'Entrada'),
  (@c, '2026-11-09 12:58:00', 'Entrada'),
  (@c, '2026-11-16 12:54:00', 'Entrada');

-- Daniela Chávez · Plan Premium · Yape · 2026-10-27 → 2026-11-26 (Vencida)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '70592836');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 70592836.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-10-27' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-10-27' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 5, '2026-10-27', '2026-11-26', 'Vencida');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-10-27 12:37:00', precio, 'Yape', 'Membresia', 'Pagado', '730702' FROM dbo.PlanMembresia WHERE id_plan = 5;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '18:00', '2026-10-27', '2026-11-26', 'Activa', '2026-10-27', '2026-10-27 12:37:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-11-02', '18:00', 'Completada', '2026-10-27 12:37:00'),
  (@r, @c, 3, '2026-11-09', '18:00', 'Completada', '2026-10-27 12:37:00'),
  (@r, @c, 3, '2026-11-16', '18:00', 'Completada', '2026-10-27 12:37:00'),
  (@r, @c, 3, '2026-11-23', '18:00', 'Completada', '2026-10-27 12:37:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-11-02 17:52:00', 'Entrada'),
  (@c, '2026-11-09 17:54:00', 'Entrada'),
  (@c, '2026-11-16 17:49:00', 'Entrada'),
  (@c, '2026-11-23 17:46:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 3, '09:00', '2026-10-27', '2026-11-26', 'Activa', '2026-10-27', '2026-10-27 12:37:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-28', '09:00', 'Completada', '2026-10-27 12:37:00'),
  (@r, @c, 3, '2026-11-04', '09:00', 'Completada', '2026-10-27 12:37:00'),
  (@r, @c, 3, '2026-11-11', '09:00', 'Completada', '2026-10-27 12:37:00'),
  (@r, @c, 3, '2026-11-18', '09:00', 'Completada', '2026-10-27 12:37:00'),
  (@r, @c, 3, '2026-11-25', '09:00', 'Completada', '2026-10-27 12:37:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-28 08:48:00', 'Entrada'),
  (@c, '2026-11-04 08:55:00', 'Entrada'),
  (@c, '2026-11-11 08:52:00', 'Entrada'),
  (@c, '2026-11-18 08:55:00', 'Entrada'),
  (@c, '2026-11-25 08:46:00', 'Entrada');

-- Gabriel Espinoza · Plan Pro · Tarjeta · 2026-10-30 → 2026-11-29 (Vencida)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '73281605');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 73281605.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-10-30' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-10-30' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 6, '2026-10-30', '2026-11-29', 'Vencida');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-10-30 16:20:00', precio, 'Tarjeta', 'Membresia', 'Pagado', '621216' FROM dbo.PlanMembresia WHERE id_plan = 6;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 3, '10:00', '2026-10-30', '2026-11-29', 'Activa', '2026-10-30', '2026-10-30 16:20:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-11-04', '10:00', 'Completada', '2026-10-30 16:20:00'),
  (@r, @c, 3, '2026-11-11', '10:00', 'Completada', '2026-10-30 16:20:00'),
  (@r, @c, 3, '2026-11-18', '10:00', 'Completada', '2026-10-30 16:20:00'),
  (@r, @c, 3, '2026-11-25', '10:00', 'Completada', '2026-10-30 16:20:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-11-04 09:49:00', 'Entrada'),
  (@c, '2026-11-11 09:45:00', 'Entrada'),
  (@c, '2026-11-18 09:45:00', 'Entrada'),
  (@c, '2026-11-25 09:48:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 5, '21:00', '2026-10-30', '2026-11-29', 'Activa', '2026-10-30', '2026-10-30 16:20:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-10-30', '21:00', 'Completada', '2026-10-30 16:20:00'),
  (@r, @c, 3, '2026-11-06', '21:00', 'Completada', '2026-10-30 16:20:00'),
  (@r, @c, 3, '2026-11-13', '21:00', 'Completada', '2026-10-30 16:20:00'),
  (@r, @c, 3, '2026-11-20', '21:00', 'Completada', '2026-10-30 16:20:00'),
  (@r, @c, 3, '2026-11-27', '21:00', 'Completada', '2026-10-30 16:20:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-10-30 20:55:00', 'Entrada'),
  (@c, '2026-11-06 20:58:00', 'Entrada'),
  (@c, '2026-11-13 20:49:00', 'Entrada'),
  (@c, '2026-11-20 20:54:00', 'Entrada'),
  (@c, '2026-11-27 20:47:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '10:00', '2026-10-30', '2026-11-29', 'Activa', '2026-10-30', '2026-10-30 16:20:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-11-02', '10:00', 'Completada', '2026-10-30 16:20:00'),
  (@r, @c, 3, '2026-11-09', '10:00', 'Completada', '2026-10-30 16:20:00'),
  (@r, @c, 3, '2026-11-16', '10:00', 'Completada', '2026-10-30 16:20:00'),
  (@r, @c, 3, '2026-11-23', '10:00', 'Completada', '2026-10-30 16:20:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-11-02 09:50:00', 'Entrada'),
  (@c, '2026-11-09 09:51:00', 'Entrada'),
  (@c, '2026-11-16 09:54:00', 'Entrada'),
  (@c, '2026-11-23 09:48:00', 'Entrada');

-- Paola Herrera · Plan Básico · Yape · 2026-11-04 → 2026-12-04 (Vencida)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '71840572');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 71840572.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-11-04' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-11-04' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 4, '2026-11-04', '2026-12-04', 'Vencida');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-11-04 11:05:00', precio, 'Yape', 'Membresia', 'Pagado', '580460' FROM dbo.PlanMembresia WHERE id_plan = 4;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '11:00', '2026-11-04', '2026-12-04', 'Activa', '2026-11-04', '2026-11-04 11:05:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-11-09', '11:00', 'Completada', '2026-11-04 11:05:00'),
  (@r, @c, 3, '2026-11-16', '11:00', 'Completada', '2026-11-04 11:05:00'),
  (@r, @c, 3, '2026-11-23', '11:00', 'Completada', '2026-11-04 11:05:00'),
  (@r, @c, 3, '2026-11-30', '11:00', 'Completada', '2026-11-04 11:05:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-11-09 10:57:00', 'Entrada'),
  (@c, '2026-11-16 10:46:00', 'Entrada'),
  (@c, '2026-11-23 10:52:00', 'Entrada'),
  (@c, '2026-11-30 10:46:00', 'Entrada');

-- Renzo Cárdenas · Plan Pro · Tarjeta · 2026-11-10 → 2026-12-10 (Activa)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '72619340');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 72619340.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-11-10' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-11-10' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 6, '2026-11-10', '2026-12-10', 'Activa');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-11-10 18:10:00', precio, 'Tarjeta', 'Membresia', 'Pagado', '458548' FROM dbo.PlanMembresia WHERE id_plan = 6;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '15:00', '2026-11-10', '2026-12-10', 'Activa', '2026-11-10', '2026-11-10 18:10:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-11-16', '15:00', 'Completada', '2026-11-10 18:10:00'),
  (@r, @c, 3, '2026-11-23', '15:00', 'Completada', '2026-11-10 18:10:00'),
  (@r, @c, 3, '2026-11-30', '15:00', 'Completada', '2026-11-10 18:10:00'),
  (@r, @c, 3, '2026-12-07', '15:00', 'Reservada', '2026-11-10 18:10:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-11-16 14:58:00', 'Entrada'),
  (@c, '2026-11-23 14:48:00', 'Entrada'),
  (@c, '2026-11-30 14:57:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 3, '06:00', '2026-11-10', '2026-12-10', 'Activa', '2026-11-10', '2026-11-10 18:10:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-11-11', '06:00', 'Completada', '2026-11-10 18:10:00'),
  (@r, @c, 3, '2026-11-18', '06:00', 'Completada', '2026-11-10 18:10:00'),
  (@r, @c, 3, '2026-11-25', '06:00', 'Completada', '2026-11-10 18:10:00'),
  (@r, @c, 3, '2026-12-02', '06:00', 'Completada', '2026-11-10 18:10:00'),
  (@r, @c, 3, '2026-12-09', '06:00', 'Reservada', '2026-11-10 18:10:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-11-11 05:52:00', 'Entrada'),
  (@c, '2026-11-18 05:45:00', 'Entrada'),
  (@c, '2026-11-25 05:52:00', 'Entrada'),
  (@c, '2026-12-02 05:50:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 5, '17:00', '2026-11-10', '2026-12-10', 'Activa', '2026-11-10', '2026-11-10 18:10:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-11-13', '17:00', 'Completada', '2026-11-10 18:10:00'),
  (@r, @c, 3, '2026-11-20', '17:00', 'Completada', '2026-11-10 18:10:00'),
  (@r, @c, 3, '2026-11-27', '17:00', 'Completada', '2026-11-10 18:10:00'),
  (@r, @c, 3, '2026-12-04', '17:00', 'Completada', '2026-11-10 18:10:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-11-13 16:55:00', 'Entrada'),
  (@c, '2026-11-20 16:45:00', 'Entrada'),
  (@c, '2026-11-27 16:47:00', 'Entrada'),
  (@c, '2026-12-04 16:48:00', 'Entrada');

-- Ximena Morales · Plan Premium · Yape · 2026-11-15 → 2026-12-15 (Activa)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '70973514');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 70973514.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-11-15' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-11-15' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 5, '2026-11-15', '2026-12-15', 'Activa');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-11-15 09:50:00', precio, 'Yape', 'Membresia', 'Pagado', '104954' FROM dbo.PlanMembresia WHERE id_plan = 5;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '22:00', '2026-11-15', '2026-12-15', 'Activa', '2026-11-15', '2026-11-15 09:50:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-11-16', '22:00', 'Completada', '2026-11-15 09:50:00'),
  (@r, @c, 3, '2026-11-23', '22:00', 'Completada', '2026-11-15 09:50:00'),
  (@r, @c, 3, '2026-11-30', '22:00', 'Completada', '2026-11-15 09:50:00'),
  (@r, @c, 3, '2026-12-07', '22:00', 'Reservada', '2026-11-15 09:50:00'),
  (@r, @c, 3, '2026-12-14', '22:00', 'Reservada', '2026-11-15 09:50:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-11-16 21:58:00', 'Entrada'),
  (@c, '2026-11-23 21:58:00', 'Entrada'),
  (@c, '2026-11-30 21:50:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 5, '20:00', '2026-11-15', '2026-12-15', 'Activa', '2026-11-15', '2026-11-15 09:50:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-11-20', '20:00', 'Completada', '2026-11-15 09:50:00'),
  (@r, @c, 3, '2026-11-27', '20:00', 'Completada', '2026-11-15 09:50:00'),
  (@r, @c, 3, '2026-12-04', '20:00', 'Completada', '2026-11-15 09:50:00'),
  (@r, @c, 3, '2026-12-11', '20:00', 'Reservada', '2026-11-15 09:50:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-11-20 19:54:00', 'Entrada'),
  (@c, '2026-11-27 19:58:00', 'Entrada'),
  (@c, '2026-12-04 19:52:00', 'Entrada');

-- Bruno Delgado · Plan Premium · Tarjeta · 2026-11-21 → 2026-12-21 (Activa)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '73746029');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 73746029.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-11-21' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-11-21' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 5, '2026-11-21', '2026-12-21', 'Activa');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-11-21 19:45:00', precio, 'Tarjeta', 'Membresia', 'Pagado', '411282' FROM dbo.PlanMembresia WHERE id_plan = 5;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '12:00', '2026-11-21', '2026-12-21', 'Activa', '2026-11-21', '2026-11-21 19:45:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-11-23', '12:00', 'Completada', '2026-11-21 19:45:00'),
  (@r, @c, 3, '2026-11-30', '12:00', 'Completada', '2026-11-21 19:45:00'),
  (@r, @c, 3, '2026-12-07', '12:00', 'Reservada', '2026-11-21 19:45:00'),
  (@r, @c, 3, '2026-12-14', '12:00', 'Reservada', '2026-11-21 19:45:00'),
  (@r, @c, 3, '2026-12-21', '12:00', 'Reservada', '2026-11-21 19:45:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-11-23 11:48:00', 'Entrada'),
  (@c, '2026-11-30 11:58:00', 'Entrada');
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 3, '11:00', '2026-11-21', '2026-12-21', 'Activa', '2026-11-21', '2026-11-21 19:45:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-11-25', '11:00', 'Completada', '2026-11-21 19:45:00'),
  (@r, @c, 3, '2026-12-02', '11:00', 'Completada', '2026-11-21 19:45:00'),
  (@r, @c, 3, '2026-12-09', '11:00', 'Reservada', '2026-11-21 19:45:00'),
  (@r, @c, 3, '2026-12-16', '11:00', 'Reservada', '2026-11-21 19:45:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-11-25 10:49:00', 'Entrada'),
  (@c, '2026-12-02 10:52:00', 'Entrada');

-- Alessandra Ríos · Plan Básico · Tarjeta · 2026-11-27 → 2026-12-27 (Activa)
SET @c = (SELECT cl.id_cliente FROM dbo.Cliente cl JOIN dbo.Usuario u ON u.id_usuario = cl.id_usuario WHERE u.dni = '71308462');
IF @c IS NULL THROW 50001, 'Falta el cliente con DNI 71308462.', 1;
UPDATE dbo.Cliente SET fecha_registro = '2026-11-27' WHERE id_cliente = @c;
UPDATE dbo.AsignacionRutina SET fecha_asignacion = '2026-11-27' WHERE id_cliente = @c;
INSERT INTO dbo.Membresia (id_cliente, id_plan, fecha_inicio, fecha_fin, estado)
VALUES (@c, 4, '2026-11-27', '2026-12-27', 'Activa');
SET @m = SCOPE_IDENTITY();
INSERT INTO dbo.Pago (id_membresia, fecha_pago, monto, metodo_pago, tipo_pago, estado_pago, codigo_operacion)
SELECT @m, '2026-11-27 08:30:00', precio, 'Tarjeta', 'Membresia', 'Pagado', '964215' FROM dbo.PlanMembresia WHERE id_plan = 4;
INSERT INTO dbo.ReservaEntrenamiento (id_membresia, id_cliente, id_entrenador, dia_semana, hora_inicio, fecha_inicio, fecha_fin, estado, fecha_ultimo_cambio, fecha_creacion)
VALUES (@m, @c, 3, 1, '13:00', '2026-11-27', '2026-12-27', 'Activa', '2026-11-27', '2026-11-27 08:30:00');
SET @r = SCOPE_IDENTITY();
INSERT INTO dbo.SesionEntrenamiento (id_reserva, id_cliente, id_entrenador, fecha_sesion, hora_inicio, estado, fecha_creacion) VALUES
  (@r, @c, 3, '2026-11-30', '13:00', 'Completada', '2026-11-27 08:30:00'),
  (@r, @c, 3, '2026-12-07', '13:00', 'Reservada', '2026-11-27 08:30:00'),
  (@r, @c, 3, '2026-12-14', '13:00', 'Reservada', '2026-11-27 08:30:00'),
  (@r, @c, 3, '2026-12-21', '13:00', 'Reservada', '2026-11-27 08:30:00');
INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro) VALUES
  (@c, '2026-11-30 12:48:00', 'Entrada');

COMMIT;
SELECT 'Historial de octubre y noviembre cargado' AS resultado;
