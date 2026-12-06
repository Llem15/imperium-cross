package com.imperiumcross.backend.portal;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/** Una fila del historial de pagos del socio autenticado. */
public record MemberPayment(
        int idPago,
        LocalDateTime fechaPago,
        String nombrePlan,
        BigDecimal monto,
        String metodoPago,
        String estadoPago,
        String codigoOperacion,
        LocalDate fechaInicio,
        LocalDate fechaFin) {
}
