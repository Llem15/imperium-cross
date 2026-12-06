USE [Imperiumcross-bd];
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF COL_LENGTH('dbo.PlanMembresia', 'horas_entrenamiento_semana') IS NULL
    BEGIN
        ALTER TABLE dbo.PlanMembresia
            ADD horas_entrenamiento_semana TINYINT NOT NULL
                CONSTRAINT DF_PlanMembresia_HorasEntrenamiento DEFAULT (0);
    END;

    IF COL_LENGTH('dbo.PlanMembresia', 'periodo_cambio_horario_dias') IS NULL
    BEGIN
        ALTER TABLE dbo.PlanMembresia
            ADD periodo_cambio_horario_dias TINYINT NOT NULL
                CONSTRAINT DF_PlanMembresia_PeriodoCambioHorario DEFAULT (0);
    END;

    EXEC(N'
    UPDATE dbo.PlanMembresia
    SET horas_entrenamiento_semana = CASE
            WHEN LOWER(LTRIM(RTRIM(nombre_plan))) IN (N''básico'', N''basico'', N''plan básico'', N''plan basico'') THEN 1
            WHEN LOWER(LTRIM(RTRIM(nombre_plan))) IN (N''premium'', N''plan premium'') THEN 2
            WHEN LOWER(LTRIM(RTRIM(nombre_plan))) IN (N''pro'', N''plan pro'') THEN 4
            ELSE horas_entrenamiento_semana
        END,
        periodo_cambio_horario_dias = CASE
            WHEN LOWER(LTRIM(RTRIM(nombre_plan))) IN (N''básico'', N''basico'', N''plan básico'', N''plan basico'') THEN 0
            WHEN LOWER(LTRIM(RTRIM(nombre_plan))) IN (N''premium'', N''plan premium'') THEN 15
            WHEN LOWER(LTRIM(RTRIM(nombre_plan))) IN (N''pro'', N''plan pro'') THEN 7
            ELSE periodo_cambio_horario_dias
        END;');

    IF OBJECT_ID('dbo.HorarioEntrenador', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.HorarioEntrenador (
            id_horario INT IDENTITY(1,1) NOT NULL
                CONSTRAINT PK_HorarioEntrenador PRIMARY KEY,
            id_entrenador INT NOT NULL,
            dia_semana TINYINT NOT NULL,
            hora_inicio TIME(0) NOT NULL,
            hora_fin TIME(0) NOT NULL,
            estado BIT NOT NULL
                CONSTRAINT DF_HorarioEntrenador_Estado DEFAULT (1),
            CONSTRAINT FK_HorarioEntrenador_Usuario
                FOREIGN KEY (id_entrenador) REFERENCES dbo.Usuario(id_usuario),
            CONSTRAINT CK_HorarioEntrenador_Dia
                CHECK (dia_semana BETWEEN 1 AND 6),
            CONSTRAINT CK_HorarioEntrenador_Horas
                CHECK (hora_inicio < hora_fin),
            CONSTRAINT UQ_HorarioEntrenador_Inicio
                UNIQUE (id_entrenador, dia_semana, hora_inicio)
        );
    END;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

SELECT nombre_plan, horas_entrenamiento_semana, periodo_cambio_horario_dias
FROM dbo.PlanMembresia;