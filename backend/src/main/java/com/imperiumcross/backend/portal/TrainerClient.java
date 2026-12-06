package com.imperiumcross.backend.portal;

import java.time.LocalDate;

/** Cliente con rutina asignada al entrenador autenticado. */
public record TrainerClient(
        int idCliente,
        String nombres,
        String apellidos,
        String correo,
        String telefono,
        String objetivo,
        String rutina,
        String nombrePlan,
        String estadoMembresia,
        LocalDate fechaFin,
        LocalDate ultimaNotaFecha,
        String ultimaNota) {
}
