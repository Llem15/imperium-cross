USE [Imperiumcross-bd];
GO

CREATE TABLE Rol (
    id_rol INT IDENTITY(1,1) PRIMARY KEY,
    nombre_rol VARCHAR(20) NOT NULL UNIQUE,
    descripcion_rol VARCHAR(80)
);
GO

CREATE TABLE Usuario (
    id_usuario INT IDENTITY(1,1) PRIMARY KEY,
    nombres VARCHAR(30) NOT NULL,
    apellidos VARCHAR(30) NOT NULL,
    dni CHAR(8) NOT NULL UNIQUE,
    telefono CHAR(9),
    correo VARCHAR(50) NOT NULL UNIQUE,
    contrasena VARCHAR(255) NOT NULL,
    id_rol INT NOT NULL,
    estado BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Usuario_Rol
        FOREIGN KEY (id_rol)
        REFERENCES Rol(id_rol)
);
GO

CREATE TABLE Cliente (
    id_cliente INT IDENTITY(1,1) PRIMARY KEY,
    id_usuario INT NOT NULL UNIQUE,
    fecha_nacimiento DATE,
    fecha_registro DATE NOT NULL DEFAULT GETDATE(),
    estado BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Cliente_Usuario
        FOREIGN KEY (id_usuario)
        REFERENCES Usuario(id_usuario)
);
GO

CREATE TABLE PlanMembresia (
    id_plan INT IDENTITY(1,1) PRIMARY KEY,
    nombre_plan VARCHAR(20) NOT NULL,
    descripcion_plan VARCHAR(100),
    duracion_dias SMALLINT NOT NULL,
    precio DECIMAL(6,2) NOT NULL,
    estado BIT NOT NULL DEFAULT 1,

    CONSTRAINT CK_PlanMembresia_Duracion
        CHECK (duracion_dias > 0),

    CONSTRAINT CK_PlanMembresia_Precio
        CHECK (precio >= 0)
);
GO

CREATE TABLE Membresia (
    id_membresia INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_plan INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    estado VARCHAR(12) NOT NULL,

    CONSTRAINT FK_Membresia_Cliente
        FOREIGN KEY (id_cliente)
        REFERENCES Cliente(id_cliente),

    CONSTRAINT FK_Membresia_Plan
        FOREIGN KEY (id_plan)
        REFERENCES PlanMembresia(id_plan),

    CONSTRAINT CK_Membresia_Fechas
        CHECK (fecha_fin >= fecha_inicio)
);
GO

CREATE TABLE Pago (
    id_pago INT IDENTITY(1,1) PRIMARY KEY,
    id_membresia INT NOT NULL,
    fecha_pago DATETIME NOT NULL DEFAULT GETDATE(),
    monto DECIMAL(6,2) NOT NULL,
    metodo_pago VARCHAR(10) NOT NULL,
    tipo_pago VARCHAR(15) NULL,
    estado_pago VARCHAR(10) NOT NULL,

    CONSTRAINT FK_Pago_Membresia
        FOREIGN KEY (id_membresia)
        REFERENCES Membresia(id_membresia),

    CONSTRAINT CK_Pago_Monto
        CHECK (monto > 0),

    CONSTRAINT CK_Pago_Estado
        CHECK (estado_pago IN ('Pendiente', 'Pagado', 'Anulado'))
);
GO

-- 7. Ejercicio
CREATE TABLE Ejercicio (
    id_ejercicio INT IDENTITY(1,1) PRIMARY KEY,
    nombre_ejercicio VARCHAR(30) NOT NULL UNIQUE,
    descripcion_ejercicio VARCHAR(120),
    grupo_muscular VARCHAR(25),
    dificultad VARCHAR(12),
    estado BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE Rutina (
    id_rutina INT IDENTITY(1,1) PRIMARY KEY,
    nombre_rutina VARCHAR(40) NOT NULL,
    nivel VARCHAR(12) NOT NULL,
    objetivo VARCHAR(35) NOT NULL,
    descripcion_rutina VARCHAR(100),
    fecha_creacion DATE NOT NULL DEFAULT GETDATE(),
    estado BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE DetalleRutina (
    id_detalle INT IDENTITY(1,1) PRIMARY KEY,
    id_rutina INT NOT NULL,
    id_ejercicio INT NOT NULL,
    series TINYINT,
    repeticiones SMALLINT,
    tiempo SMALLINT,
    descanso SMALLINT,
    orden TINYINT,

    CONSTRAINT FK_DetalleRutina_Rutina
        FOREIGN KEY (id_rutina)
        REFERENCES Rutina(id_rutina),

    CONSTRAINT FK_DetalleRutina_Ejercicio
        FOREIGN KEY (id_ejercicio)
        REFERENCES Ejercicio(id_ejercicio),

    CONSTRAINT CK_DetalleRutina_Series
        CHECK (series IS NULL OR series > 0),

    CONSTRAINT CK_DetalleRutina_Repeticiones
        CHECK (repeticiones IS NULL OR repeticiones > 0),

    CONSTRAINT CK_DetalleRutina_Tiempo
        CHECK (tiempo IS NULL OR tiempo > 0),

    CONSTRAINT CK_DetalleRutina_Descanso
        CHECK (descanso IS NULL OR descanso >= 0),

    CONSTRAINT CK_DetalleRutina_Orden
        CHECK (orden IS NULL OR orden > 0)
);
GO

-- 10. AsignacionRutina
CREATE TABLE AsignacionRutina (
    id_asignacion INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_rutina INT NOT NULL,
    fecha_asignacion DATE NOT NULL DEFAULT GETDATE(),
    estado BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_AsignacionRutina_Cliente
        FOREIGN KEY (id_cliente)
        REFERENCES Cliente(id_cliente),

    CONSTRAINT FK_AsignacionRutina_Rutina
        FOREIGN KEY (id_rutina)
        REFERENCES Rutina(id_rutina)
);
GO

CREATE TABLE Asistencia (
    id_asistencia INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente INT NOT NULL,
    fecha_hora DATETIME NOT NULL DEFAULT GETDATE(),
    tipo_registro VARCHAR(10),

    CONSTRAINT FK_Asistencia_Cliente
        FOREIGN KEY (id_cliente)
        REFERENCES Cliente(id_cliente)
);
GO

CREATE TABLE Producto (
    id_producto INT IDENTITY(1,1) PRIMARY KEY,
    nombre_producto VARCHAR(40) NOT NULL UNIQUE,
    descripcion_producto VARCHAR(100),
    precio DECIMAL(6,2) NOT NULL,
    categoria VARCHAR(15),
    estado BIT NOT NULL DEFAULT 1,

    CONSTRAINT CK_Producto_Precio
        CHECK (precio >= 0)
);
GO

-- 13. Inventario
CREATE TABLE Inventario (
    id_inventario INT IDENTITY(1,1) PRIMARY KEY,
    id_producto INT NOT NULL UNIQUE,
    stock SMALLINT NOT NULL DEFAULT 0,
    stock_minimo SMALLINT NOT NULL DEFAULT 0,
    fecha_actualizacion DATETIME NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_Inventario_Producto
        FOREIGN KEY (id_producto)
        REFERENCES Producto(id_producto),

    CONSTRAINT CK_Inventario_Stock
        CHECK (stock >= 0),

    CONSTRAINT CK_Inventario_StockMinimo
        CHECK (stock_minimo >= 0)
);
GO

CREATE TABLE Venta (
    id_venta INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente INT NULL,
    id_usuario INT NOT NULL,
    fecha_venta DATETIME NOT NULL DEFAULT GETDATE(),
    total DECIMAL(8,2) NOT NULL,
    metodo_pago VARCHAR(10) NOT NULL,

    CONSTRAINT FK_Venta_Cliente
        FOREIGN KEY (id_cliente)
        REFERENCES Cliente(id_cliente),

    CONSTRAINT FK_Venta_Usuario
        FOREIGN KEY (id_usuario)
        REFERENCES Usuario(id_usuario),

    CONSTRAINT CK_Venta_Total
        CHECK (total >= 0)
);
GO

CREATE TABLE DetalleVenta (
    id_detalle_venta INT IDENTITY(1,1) PRIMARY KEY,
    id_venta INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad SMALLINT NOT NULL,
    precio_unitario DECIMAL(6,2) NOT NULL,
    subtotal DECIMAL(8,2) NOT NULL,

    CONSTRAINT FK_DetalleVenta_Venta
        FOREIGN KEY (id_venta)
        REFERENCES Venta(id_venta),

    CONSTRAINT FK_DetalleVenta_Producto
        FOREIGN KEY (id_producto)
        REFERENCES Producto(id_producto),

    CONSTRAINT CK_DetalleVenta_Cantidad
        CHECK (cantidad > 0),

    CONSTRAINT CK_DetalleVenta_Precio
        CHECK (precio_unitario >= 0),

    CONSTRAINT CK_DetalleVenta_Subtotal
        CHECK (subtotal >= 0)
);
GO

CREATE TABLE Boleta (
    id_boleta INT IDENTITY(1,1) PRIMARY KEY,
    id_venta INT NOT NULL UNIQUE,
    serie CHAR(4) NOT NULL,
    numero INT NOT NULL,
    fecha_emision DATETIME NOT NULL DEFAULT GETDATE(),
    subtotal DECIMAL(8,2) NOT NULL,
    total DECIMAL(8,2) NOT NULL,

    CONSTRAINT FK_Boleta_Venta
        FOREIGN KEY (id_venta)
        REFERENCES Venta(id_venta),

    CONSTRAINT UQ_Boleta_Serie_Numero
        UNIQUE (serie, numero),

    CONSTRAINT CK_Boleta_Numero
        CHECK (numero > 0),

    CONSTRAINT CK_Boleta_Subtotal
        CHECK (subtotal >= 0),

    CONSTRAINT CK_Boleta_Total
        CHECK (total >= 0)
);
GO