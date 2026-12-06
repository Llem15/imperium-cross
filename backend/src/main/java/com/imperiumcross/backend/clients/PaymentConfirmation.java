package com.imperiumcross.backend.clients;

import java.util.List;

/**
 * Resultado de confirmar un pago. Si la membresía tenía horarios pendientes (inscripción en
 * efectivo), indica cuántos se reservaron y cuáles ya no tenían cupo y hay que reasignar.
 */
public record PaymentConfirmation(int reservasCreadas, List<String> horariosSinCupo) {

    public static final PaymentConfirmation NONE = new PaymentConfirmation(0, List.of());
}
