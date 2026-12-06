package com.imperiumcross.backend.portal;

import java.time.LocalDate;
import java.time.LocalTime;

/** Horario semanal activo del socio (dbo.ReservaEntrenamiento) con su próxima sesión. */
public record MemberSchedule(
        int idReserva,
        int diaSemana,
        LocalTime horaInicio,
        String entrenador,
        LocalDate proximaSesion,
        int sesionesPendientes) {
}
