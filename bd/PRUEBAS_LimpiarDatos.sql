/* =====================================================================================
   PRUEBAS MANUALES · BORRAR LOS DATOS DE LA GUÍA
   Borra SOLO lo creado al seguir docs/GUIA-PRUEBAS-MANUALES.md (Valeria, Jorge, Karen,
   Andrés, Plan Estudiante, Creatina, Hip thrust y la rutina Glúteos y Piernas).
   Ejecútalo en SSMS con tu cuenta de Windows (ic_app no tiene permiso DELETE).
   No toca a Lucía, Diego, Sofía, Melani ni al personal original.
   ===================================================================================== */
USE [Imperiumcross-bd];
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRAN;

-- Ventas de la creatina (boleta, detalle y venta)
DECLARE @ventas TABLE (id INT);
INSERT INTO @ventas SELECT DISTINCT d.id_venta FROM DetalleVenta d
JOIN Producto p ON p.id_producto = d.id_producto WHERE p.nombre_producto LIKE 'Creatina Monohidratada%';
DELETE FROM Boleta WHERE id_venta IN (SELECT id FROM @ventas);
DELETE FROM DetalleVenta WHERE id_venta IN (SELECT id FROM @ventas);
DELETE FROM Venta WHERE id_venta IN (SELECT id FROM @ventas);
DELETE FROM Inventario WHERE id_producto IN (SELECT id_producto FROM Producto WHERE nombre_producto LIKE 'Creatina Monohidratada%');
DELETE FROM Producto WHERE nombre_producto LIKE 'Creatina Monohidratada%';

-- Clientes de la guía
DECLARE @clientes TABLE (id_cliente INT, id_usuario INT);
INSERT INTO @clientes SELECT c.id_cliente, c.id_usuario FROM Cliente c
JOIN Usuario u ON u.id_usuario = c.id_usuario WHERE u.dni IN ('45672318', '71836429', '73915264');
DELETE FROM IngredienteComida WHERE id_registro_comida IN
    (SELECT id_registro_comida FROM RegistroComida WHERE id_cliente IN (SELECT id_cliente FROM @clientes));
DELETE FROM RegistroComida WHERE id_cliente IN (SELECT id_cliente FROM @clientes);
DELETE FROM SesionEntrenamiento WHERE id_cliente IN (SELECT id_cliente FROM @clientes);
DELETE FROM ReservaEntrenamiento WHERE id_cliente IN (SELECT id_cliente FROM @clientes);
DELETE FROM HorarioPendiente WHERE id_membresia IN
    (SELECT id_membresia FROM Membresia WHERE id_cliente IN (SELECT id_cliente FROM @clientes));
DELETE FROM Asistencia WHERE id_cliente IN (SELECT id_cliente FROM @clientes);
DELETE FROM Pago WHERE id_membresia IN
    (SELECT id_membresia FROM Membresia WHERE id_cliente IN (SELECT id_cliente FROM @clientes));
DELETE FROM Membresia WHERE id_cliente IN (SELECT id_cliente FROM @clientes);
DELETE FROM AsignacionRutina WHERE id_cliente IN (SELECT id_cliente FROM @clientes);
DELETE FROM NotaSeguimiento WHERE id_cliente IN (SELECT id_cliente FROM @clientes);
DELETE FROM Cliente WHERE id_cliente IN (SELECT id_cliente FROM @clientes);

-- Usuarios de la guía (los tres clientes y Karen)
DECLARE @usuarios TABLE (id INT);
INSERT INTO @usuarios SELECT id_usuario FROM Usuario WHERE dni IN ('45672318', '71836429', '73915264', '46281937');
DELETE FROM RecuperacionContrasena WHERE id_usuario IN (SELECT id FROM @usuarios);
DELETE FROM Usuario WHERE id_usuario IN (SELECT id FROM @usuarios);

-- Rutina, ejercicio y plan de la guía
DELETE FROM DetalleRutina WHERE id_rutina IN (SELECT id_rutina FROM Rutina WHERE nombre_rutina LIKE 'Gl%teos y Piernas%')
   OR id_ejercicio IN (SELECT id_ejercicio FROM Ejercicio WHERE nombre_ejercicio = 'Hip thrust con barra');
DELETE FROM AsignacionRutina WHERE id_rutina IN (SELECT id_rutina FROM Rutina WHERE nombre_rutina LIKE 'Gl%teos y Piernas%');
DELETE FROM Rutina WHERE nombre_rutina LIKE 'Gl%teos y Piernas%';
DELETE FROM Ejercicio WHERE nombre_ejercicio = 'Hip thrust con barra';
DELETE FROM PlanMembresia WHERE nombre_plan = 'Plan Estudiante'
  AND NOT EXISTS (SELECT 1 FROM Membresia m WHERE m.id_plan = PlanMembresia.id_plan);

COMMIT;
SELECT 'Datos de la guía de pruebas eliminados' AS resultado;
