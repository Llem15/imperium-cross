package com.imperiumcross.api.clients;

public record InscriptionResponse(
        int idPago,
        String codigoAprobacion,
        String estadoPago,
        int reservasCreadas) {
}
