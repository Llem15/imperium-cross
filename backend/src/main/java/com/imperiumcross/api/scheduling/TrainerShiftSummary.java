package com.imperiumcross.api.scheduling;

import java.time.LocalTime;

public record TrainerShiftSummary(
        int diaSemana,
        LocalTime horaInicio,
        LocalTime horaFin) {
}
