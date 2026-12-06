USE [Imperiumcross-bd];
GO

IF COL_LENGTH('dbo.Pago', 'codigo_operacion') IS NULL
BEGIN
    ALTER TABLE dbo.Pago ADD codigo_operacion VARCHAR(40) NULL;
END;
GO

UPDATE dbo.Pago
SET codigo_operacion = 'IC-' + UPPER(REPLACE(CONVERT(VARCHAR(36), NEWID()), '-', ''))
WHERE codigo_operacion IS NULL
  AND estado_pago = 'Pendiente';
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'UX_Pago_codigo_operacion'
      AND object_id = OBJECT_ID('dbo.Pago')
)
BEGIN
    CREATE UNIQUE INDEX UX_Pago_codigo_operacion
        ON dbo.Pago(codigo_operacion)
        WHERE codigo_operacion IS NOT NULL;
END;
GO
