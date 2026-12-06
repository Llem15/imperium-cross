USE [Imperiumcross-bd];
GO

INSERT INTO Ejercicio
(nombre_ejercicio, descripcion_ejercicio, grupo_muscular, dificultad)
VALUES
('Squat', 'Sentadilla con peso corporal', 'Piernas', 'Basico'),
('Push Up', 'Flexion de brazos', 'Pecho', 'Basico'),
('Lunge', 'Zancada alternada', 'Piernas', 'Basico'),
('Plank', 'Plancha isometrica', 'Core', 'Basico'),
('Bench Press', 'Press de banca con barra', 'Pecho', 'Intermedio'),
('Deadlift', 'Levantamiento con barra', 'Espalda', 'Intermedio'),
('Pull Up', 'Dominada con agarre fijo', 'Espalda', 'Intermedio'),
('Shoulder Press', 'Press de hombros', 'Hombros', 'Intermedio'),
('Barbell Squat', 'Sentadilla con barra', 'Piernas', 'Avanzado'),
('Barbell Row', 'Remo con barra', 'Espalda', 'Avanzado'),
('Bulgarian Split', 'Sentadilla bulgara', 'Piernas', 'Avanzado'),
('Burpee', 'Ejercicio de cuerpo completo', 'Full Body', 'Avanzado');
GO

INSERT INTO Rutina
(nombre_rutina, nivel, objetivo, descripcion_rutina, fecha_creacion)
VALUES
('Adaptacion y Acondicionamiento', 'Basico', 'Adaptacion', 'Mejora la condicion fisica inicial', '2026-09-30'),
('Perdida de Peso', 'Intermedio', 'Perdida de peso', 'Favorece el gasto calorico', '2026-09-30'),
('Ganancia Muscular', 'Intermedio', 'Ganancia muscular', 'Estimula el desarrollo muscular', '2026-09-30'),
('Definicion Muscular', 'Avanzado', 'Definicion', 'Favorece la definicion muscular', '2026-09-30'),
('Fuerza Avanzada', 'Avanzado', 'Fuerza', 'Enfocada en el desarrollo de fuerza', '2026-09-30');
GO

INSERT INTO DetalleRutina
(id_rutina, id_ejercicio, series, repeticiones, tiempo, descanso, orden)
VALUES
(1, 1, 3, 12, NULL, 60, 1),
(1, 2, 3, 10, NULL, 60, 2),
(1, 3, 3, 10, NULL, 60, 3),
(1, 4, NULL, NULL, 30, 60, 4),

(2, 1, 3, 15, NULL, 75, 1),
(2, 3, 3, 12, NULL, 75, 2),
(2, 2, 3, 12, NULL, 60, 3),
(2, 4, NULL, NULL, 45, 60, 4),

(3, 5, 4, 10, NULL, 90, 1),
(3, 6, 4, 8, NULL, 120, 2),
(3, 7, 3, 8, NULL, 90, 3),
(3, 8, 3, 10, NULL, 90, 4),

(4, 9, 4, 8, NULL, 120, 1),
(4, 10, 4, 8, NULL, 120, 2),
(4, 11, 3, 10, NULL, 90, 3),
(4, 12, 3, NULL, 60, 75, 4),

(5, 9, 5, 5, NULL, 180, 1),
(5, 6, 5, 5, NULL, 180, 2),
(5, 10, 4, 6, NULL, 150, 3);
GO