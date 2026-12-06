package com.imperiumcross.backend.portal;

import java.time.LocalDate;
import java.time.LocalTime;

/** Sesión reservada (dbo.SesionEntrenamiento) que el entrenador tiene por delante. */
public record TrainerSession(
        int idSesion,
        LocalDate fecha,
        LocalTime horaInicio,
        int idCliente,
        String cliente,
        String nombrePlan) {
}
