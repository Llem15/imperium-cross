USE [Imperiumcross-bd];
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF COL_LENGTH('dbo.Cliente', 'objetivo') IS NULL
    BEGIN
        ALTER TABLE dbo.Cliente
            ADD objetivo VARCHAR(35) NULL;
    END;

    IF COL_LENGTH('dbo.AsignacionRutina', 'id_entrenador') IS NULL
    BEGIN
        ALTER TABLE dbo.AsignacionRutina
            ADD id_entrenador INT NULL;
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM sys.foreign_keys
        WHERE name = 'FK_AsignacionRutina_Entrenador'
          AND parent_object_id = OBJECT_ID('dbo.AsignacionRutina')
    )
    BEGIN
        EXEC('ALTER TABLE dbo.AsignacionRutina
                ADD CONSTRAINT FK_AsignacionRutina_Entrenador
                    FOREIGN KEY (id_entrenador) REFERENCES dbo.Usuario(id_usuario);');
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM sys.indexes
        WHERE name = 'IX_AsignacionRutina_Entrenador_Activa'
          AND object_id = OBJECT_ID('dbo.AsignacionRutina')
    )
    BEGIN
        EXEC('CREATE INDEX IX_AsignacionRutina_Entrenador_Activa
                ON dbo.AsignacionRutina (id_entrenador, estado)
                WHERE id_entrenador IS NOT NULL;');
    END;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO