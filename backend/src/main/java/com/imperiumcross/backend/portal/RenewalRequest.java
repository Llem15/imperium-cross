package com.imperiumcross.backend.portal;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

/** Renovación pagada por el socio desde /socio/pagos (efectivo se paga en recepción). */
public record RenewalRequest(
        @NotBlank @Pattern(regexp = "^(Yape|Tarjeta)$") String metodoPago,
        @NotBlank @Pattern(regexp = "^\\d{6}$", message = "Ingresa un código de aprobación de 6 dígitos.")
        String codigoAprobacion) {
}
