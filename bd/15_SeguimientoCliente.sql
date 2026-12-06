/*
  15 - Notas de seguimiento del entrenador sobre sus clientes.
  Lo usa /entrenador/seguimiento y la columna "Último seguimiento" de /entrenador/clientes.
  Se puede ejecutar varias veces: solo crea lo que falta.
*/
USE [Imperiumcross-bd];
GO

IF OBJECT_ID('dbo.NotaSeguimiento', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.NotaSeguimiento (
        id_nota        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_NotaSeguimiento PRIMARY KEY,
        id_cliente     INT          NOT NULL CONSTRAINT FK_NotaSeguimiento_Cliente REFERENCES dbo.Cliente(id_cliente),
        id_entrenador  INT          NOT NULL CONSTRAINT FK_NotaSeguimiento_Entrenador REFERENCES dbo.Usuario(id_usuario),
        fecha          DATE         NOT NULL,
        nota           VARCHAR(500) NOT NULL,
        fecha_registro DATETIME2(0) NOT NULL CONSTRAINT DF_NotaSeguimiento_FechaRegistro DEFAULT SYSDATETIME()
    );
    CREATE INDEX IX_NotaSeguimiento_Cliente_Fecha
        ON dbo.NotaSeguimiento (id_cliente, fecha DESC, id_nota DESC);
END;
GO

GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.NotaSeguimiento TO [ic_app];
GO
