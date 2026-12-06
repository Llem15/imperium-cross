/*
  14 - Sección nutricional del socio.
  Crea dbo.RegistroComida y dbo.IngredienteComida y da permisos a ic_app.
  Se puede ejecutar varias veces: solo crea lo que falta.
  Si se cambian nombres de tablas o columnas, actualizar también
  backend/src/main/java/com/imperiumcross/backend/nutrition/JdbcNutritionRepository.java.
*/
USE [Imperiumcross-bd];
GO

IF OBJECT_ID('dbo.RegistroComida', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.RegistroComida (
        id_registro_comida INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_RegistroComida PRIMARY KEY,
        id_cliente         INT            NOT NULL CONSTRAINT FK_RegistroComida_Cliente REFERENCES dbo.Cliente(id_cliente),
        nombre_plato       VARCHAR(120)   NOT NULL,
        porcion            VARCHAR(80)    NOT NULL,
        calorias           DECIMAL(7,1)   NOT NULL,
        proteinas_g        DECIMAL(6,1)   NOT NULL,
        carbohidratos_g    DECIMAL(6,1)   NOT NULL,
        grasas_g           DECIMAL(6,1)   NOT NULL,
        fibra_g            DECIMAL(6,1)   NOT NULL,
        sodio_mg           DECIMAL(7,1)   NOT NULL,
        consejo            VARCHAR(400)   NULL,
        imagen             VARBINARY(MAX) NULL,
        tipo_imagen        VARCHAR(30)    NULL,
        proveedor_ia       VARCHAR(30)    NOT NULL,
        estado             VARCHAR(15)    NOT NULL CONSTRAINT CK_RegistroComida_Estado
                           CHECK (estado IN ('Pendiente', 'Guardado', 'Eliminado')),
        fecha_analisis     DATETIME2(0)   NOT NULL CONSTRAINT DF_RegistroComida_FechaAnalisis DEFAULT SYSDATETIME(),
        fecha_registro     DATETIME2(0)   NULL
    );
    CREATE INDEX IX_RegistroComida_Cliente_Estado_Fecha
        ON dbo.RegistroComida (id_cliente, estado, fecha_registro DESC);
END;
GO

IF OBJECT_ID('dbo.IngredienteComida', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.IngredienteComida (
        id_ingrediente_comida INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_IngredienteComida PRIMARY KEY,
        id_registro_comida    INT          NOT NULL CONSTRAINT FK_IngredienteComida_Registro
                              REFERENCES dbo.RegistroComida(id_registro_comida) ON DELETE CASCADE,
        nombre                VARCHAR(80)  NOT NULL,
        porcion               VARCHAR(60)  NOT NULL,
        calorias              DECIMAL(7,1) NOT NULL,
        orden                 TINYINT      NOT NULL
    );
END;
GO

GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.RegistroComida TO [ic_app];
GRANT SELECT, INSERT, DELETE ON OBJECT::dbo.IngredienteComida TO [ic_app];
GO
