-- 17: horarios elegidos en una inscripción en efectivo (se reservan al confirmar el pago)
-- y permisos de ic_app sobre RecuperacionContrasena (script 09) para "Olvidé mi contraseña".
-- Idempotente: se puede ejecutar más de una vez.
USE [Imperiumcross-bd];
GO

IF OBJECT_ID('dbo.HorarioPendiente', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.HorarioPendiente (
        id_horario_pendiente INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_HorarioPendiente PRIMARY KEY,
        id_membresia         INT       NOT NULL
            CONSTRAINT FK_HorarioPendiente_Membresia REFERENCES dbo.Membresia(id_membresia),
        dia_semana           TINYINT   NOT NULL
            CONSTRAINT CK_HorarioPendiente_Dia CHECK (dia_semana BETWEEN 1 AND 6),
        hora_inicio          TIME(0)   NOT NULL,
        fecha_registro       DATETIME2 NOT NULL
            CONSTRAINT DF_HorarioPendiente_Fecha DEFAULT SYSDATETIME(),
        CONSTRAINT UQ_HorarioPendiente_Dia UNIQUE (id_membresia, dia_semana)
    );
END
GO

GRANT SELECT, INSERT, DELETE ON dbo.HorarioPendiente TO ic_app;
GRANT SELECT, INSERT, UPDATE ON dbo.RecuperacionContrasena TO ic_app;
GO
