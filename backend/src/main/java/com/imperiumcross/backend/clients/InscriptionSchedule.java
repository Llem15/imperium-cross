package com.imperiumcross.backend.clients;

import java.time.LocalTime;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

/** Día (1 = lunes … 6 = sábado) y hora de inicio que el socio eligió al inscribirse. */
public record InscriptionSchedule(
        @NotNull @Min(1) @Max(6) Integer diaSemana,
        @NotNull LocalTime horaInicio) {
}
