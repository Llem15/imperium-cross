package com.imperiumcross.backend.clients;

import java.util.List;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/**
 * `horarios` son las sesiones semanales elegidas en el formulario. Con Yape o Tarjeta se reservan en
 * la misma transacción. En Efectivo no se reservan aquí, porque una reserva exige el pago confirmado:
 * Administración las registra en Reservas cuando recepción confirma el cobro.
 */
public record InscriptionRequest(
        @NotBlank @Size(max = 30) @Pattern(regexp = "^[\\p{L}]+( [\\p{L}]+)*$") String nombres,
        @NotBlank @Size(max = 30) @Pattern(regexp = "^[\\p{L}]+( [\\p{L}]+)*$") String apellidos,
        @NotBlank @Pattern(regexp = "\\d{8}") String dni,
        @NotBlank @Pattern(regexp = "9\\d{8}") String telefono,
        @NotBlank @Email @Size(max = 50) String correo,
        @NotBlank @Pattern(regexp = "^(?=.*\\p{L})(?=.*\\d).{8,72}$") String contrasena,
        @NotBlank @Size(max = 35) String objetivo,
        @NotBlank @Pattern(regexp = "^(basico|premium|pro)$") String plan,
        @NotBlank @Pattern(regexp = "^(Yape|Tarjeta|Efectivo)$") String metodoPago,
        @NotNull @Pattern(regexp = "^(|\\d{6})$") String codigoAprobacion,
        @Size(max = 6) List<@Valid @NotNull InscriptionSchedule> horarios) {

    public InscriptionRequest {
        horarios = horarios == null ? List.of() : List.copyOf(horarios);
    }
}
