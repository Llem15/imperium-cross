/* =====================================================================================
   20 · ELIMINAR CLIENTES SIN PAGOS Y ASISTENCIA MARCADA POR EL ENTRENADOR
   1) La sesión puede quedar 'Ausente' cuando el entrenador marca que el cliente no asistió.
   2) ic_app puede borrar las filas de un cliente que nunca pagó ni compró (Administración →
      Clientes → Eliminar). El backend rechaza la eliminación si tiene pagos o ventas.
   3) Tipos de asistencia: 'Ingreso' (Recepción) y 'Sesion' (marcada por el entrenador).
   Ejecutar con la cuenta de Windows.
   ===================================================================================== */
USE [Imperiumcross-bd];
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRAN;

ALTER TABLE dbo.SesionEntrenamiento DROP CONSTRAINT CK_SesionEntrenamiento_Estado;
ALTER TABLE dbo.SesionEntrenamiento WITH CHECK ADD CONSTRAINT CK_SesionEntrenamiento_Estado
    CHECK (estado IN ('Reservada', 'Completada', 'Ausente', 'Cancelada'));

GRANT DELETE ON dbo.IngredienteComida TO ic_app;
GRANT DELETE ON dbo.RegistroComida TO ic_app;
GRANT DELETE ON dbo.SesionEntrenamiento TO ic_app;
GRANT DELETE ON dbo.ReservaEntrenamiento TO ic_app;
GRANT DELETE ON dbo.Pago TO ic_app;
GRANT DELETE ON dbo.Membresia TO ic_app;
GRANT DELETE ON dbo.Asistencia TO ic_app;
GRANT DELETE ON dbo.AsignacionRutina TO ic_app;
GRANT DELETE ON dbo.NotaSeguimiento TO ic_app;
GRANT DELETE ON dbo.Cliente TO ic_app;
GRANT DELETE ON dbo.RecuperacionContrasena TO ic_app;
GRANT DELETE ON dbo.Usuario TO ic_app;

-- Las asistencias cargadas para las sesiones ya completadas cuentan como asistencia de sesión;
-- el registro antiguo de setiembre, como ingreso por Recepción.
UPDATE a SET tipo_registro = 'Sesion'
FROM dbo.Asistencia a
WHERE a.tipo_registro = 'Entrada'
  AND EXISTS (SELECT 1 FROM dbo.SesionEntrenamiento s
              WHERE s.id_cliente = a.id_cliente AND s.fecha_sesion = CAST(a.fecha_hora AS DATE)
                AND s.estado = 'Completada');
UPDATE dbo.Asistencia SET tipo_registro = 'Ingreso' WHERE tipo_registro = 'Entrada';

COMMIT;
SELECT tipo_registro, COUNT(*) AS asistencias FROM dbo.Asistencia GROUP BY tipo_registro;
