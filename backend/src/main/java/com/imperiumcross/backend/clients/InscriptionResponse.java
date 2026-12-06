package com.imperiumcross.backend.clients;

public record InscriptionResponse(
        int idPago,
        String codigoAprobacion,
        String estadoPago,
        int reservasCreadas) {
}
