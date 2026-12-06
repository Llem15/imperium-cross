package com.imperiumcross.backend.portal;

import java.time.LocalDate;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PastOrPresent;
import jakarta.validation.constraints.Size;

public record TrackingNoteRequest(
        @NotNull @PastOrPresent(message = "La fecha no puede ser futura.") LocalDate fecha,
        @NotBlank @Size(max = 500) String nota) {
}
