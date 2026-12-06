USE [Imperiumcross-bd];
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID('dbo.ReservaEntrenamiento', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.ReservaEntrenamiento (
            id_reserva INT IDENTITY(1,1) NOT NULL
                CONSTRAINT PK_ReservaEntrenamiento PRIMARY KEY,
            id_membresia INT NOT NULL,
            id_cliente INT NOT NULL,
            id_entrenador INT NOT NULL,
            dia_semana TINYINT NOT NULL,
            hora_inicio TIME(0) NOT NULL,
            fecha_inicio DATE NOT NULL,
            fecha_fin DATE NOT NULL,
            estado VARCHAR(15) NOT NULL
                CONSTRAINT DF_ReservaEntrenamiento_Estado DEFAULT ('Activa'),
            fecha_ultimo_cambio DATE NOT NULL
                CONSTRAINT DF_ReservaEntrenamiento_UltimoCambio DEFAULT (CONVERT(DATE, GETDATE())),
            fecha_creacion DATETIME2(0) NOT NULL
                CONSTRAINT DF_ReservaEntrenamiento_FechaCreacion DEFAULT (SYSDATETIME()),
            CONSTRAINT FK_ReservaEntrenamiento_Membresia
                FOREIGN KEY (id_membresia) REFERENCES dbo.Membresia(id_membresia),
            CONSTRAINT FK_ReservaEntrenamiento_Cliente
                FOREIGN KEY (id_cliente) REFERENCES dbo.Cliente(id_cliente),
            CONSTRAINT FK_ReservaEntrenamiento_Entrenador
                FOREIGN KEY (id_entrenador) REFERENCES dbo.Usuario(id_usuario),
            CONSTRAINT CK_ReservaEntrenamiento_Dia
                CHECK (dia_semana BETWEEN 1 AND 6),
            CONSTRAINT CK_ReservaEntrenamiento_Fechas
                CHECK (fecha_inicio <= fecha_fin),
            CONSTRAINT CK_ReservaEntrenamiento_Estado
                CHECK (estado IN ('Activa', 'Cancelada'))
        );
    END;

    IF COL_LENGTH('dbo.ReservaEntrenamiento', 'fecha_ultimo_cambio') IS NULL
    BEGIN
        ALTER TABLE dbo.ReservaEntrenamiento
            ADD fecha_ultimo_cambio DATE NOT NULL
                CONSTRAINT DF_ReservaEntrenamiento_UltimoCambio
                DEFAULT (CONVERT(DATE, GETDATE())) WITH VALUES;
    END;

    IF OBJECT_ID('dbo.SesionEntrenamiento', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.SesionEntrenamiento (
            id_sesion INT IDENTITY(1,1) NOT NULL
                CONSTRAINT PK_SesionEntrenamiento PRIMARY KEY,
            id_reserva INT NOT NULL,
            id_cliente INT NOT NULL,
            id_entrenador INT NOT NULL,
            fecha_sesion DATE NOT NULL,
            hora_inicio TIME(0) NOT NULL,
            estado VARCHAR(15) NOT NULL
                CONSTRAINT DF_SesionEntrenamiento_Estado DEFAULT ('Reservada'),
            fecha_creacion DATETIME2(0) NOT NULL
                CONSTRAINT DF_SesionEntrenamiento_FechaCreacion DEFAULT (SYSDATETIME()),
            CONSTRAINT FK_SesionEntrenamiento_Reserva
                FOREIGN KEY (id_reserva) REFERENCES dbo.ReservaEntrenamiento(id_reserva),
            CONSTRAINT FK_SesionEntrenamiento_Cliente
                FOREIGN KEY (id_cliente) REFERENCES dbo.Cliente(id_cliente),
            CONSTRAINT FK_SesionEntrenamiento_Entrenador
                FOREIGN KEY (id_entrenador) REFERENCES dbo.Usuario(id_usuario),
            CONSTRAINT CK_SesionEntrenamiento_Estado
                CHECK (estado IN ('Reservada', 'Cancelada', 'Completada'))
        );
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM sys.indexes
        WHERE name = 'IX_ReservaEntrenamiento_Membresia_Estado'
          AND object_id = OBJECT_ID('dbo.ReservaEntrenamiento')
    )
    BEGIN
        CREATE INDEX IX_ReservaEntrenamiento_Membresia_Estado
            ON dbo.ReservaEntrenamiento (id_membresia, estado);
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM sys.indexes
        WHERE name = 'IX_SesionEntrenamiento_Fecha_Estado'
          AND object_id = OBJECT_ID('dbo.SesionEntrenamiento')
    )
    BEGIN
        CREATE INDEX IX_SesionEntrenamiento_Fecha_Estado
            ON dbo.SesionEntrenamiento (fecha_sesion, estado)
            INCLUDE (id_entrenador, id_cliente, hora_inicio, id_reserva);
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM sys.indexes
        WHERE name = 'UX_SesionEntrenamiento_Entrenador_Activa'
          AND object_id = OBJECT_ID('dbo.SesionEntrenamiento')
    )
    BEGIN
        CREATE UNIQUE INDEX UX_SesionEntrenamiento_Entrenador_Activa
            ON dbo.SesionEntrenamiento (id_entrenador, fecha_sesion, hora_inicio)
            WHERE estado = 'Reservada';
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM sys.indexes
        WHERE name = 'UX_SesionEntrenamiento_Cliente_Activa'
          AND object_id = OBJECT_ID('dbo.SesionEntrenamiento')
    )
    BEGIN
        CREATE UNIQUE INDEX UX_SesionEntrenamiento_Cliente_Activa
            ON dbo.SesionEntrenamiento (id_cliente, fecha_sesion, hora_inicio)
            WHERE estado = 'Reservada';
    END;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

