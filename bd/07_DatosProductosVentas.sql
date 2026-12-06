USE [Imperiumcross-bd];
GO

INSERT INTO Producto
(nombre_producto, descripcion_producto, precio, categoria)
VALUES
('Whey 3kg Chocolate', 'Proteina whey sabor chocolate', 90.00, 'Suplemento'),
('Guantes Rojos', 'Guantes deportivos rojos', 20.00, 'Accesorio');
GO

INSERT INTO Inventario
(id_producto, stock, stock_minimo)
VALUES
(1, 11, 5),
(2, 9, 5);
GO

INSERT INTO Venta
(id_cliente, id_usuario, fecha_venta, total, metodo_pago)
VALUES
(1, 3, '2026-09-27 17:50:00', 110.00, 'Efectivo');
GO

INSERT INTO DetalleVenta
(id_venta, id_producto, cantidad, precio_unitario, subtotal)
VALUES
(1, 1, 1, 90.00, 90.00),
(1, 2, 1, 20.00, 20.00);
GO

INSERT INTO Boleta
(id_venta, serie, numero, fecha_emision, subtotal, total)
VALUES
(1, 'B001', 1, '2026-09-27 17:50:00', 110.00, 110.00);
GO