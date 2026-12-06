USE [Imperiumcross-bd];
GO

CREATE TABLE RecuperacionContrasena (
    id_recuperacion INT IDENTITY(1,1) PRIMARY KEY,
    id_usuario      INT          NOT NULL,
    token_hash      CHAR(64)     NOT NULL,   
    expira          DATETIME2    NOT NULL,
    usado           BIT          NOT NULL DEFAULT 0,
    creado          DATETIME2    NOT NULL,
    CONSTRAINT FK_Recuperacion_Usuario FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario),
    CONSTRAINT UQ_Recuperacion_Token UNIQUE (token_hash)
);
GO

CREATE INDEX IX_Recuperacion_Usuario ON RecuperacionContrasena(id_usuario);
GO
