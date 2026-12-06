package com.imperiumcross.backend.portal;

import java.time.LocalDate;

public record RenewalResponse(int idPago, String codigoAprobacion, LocalDate fechaInicio, LocalDate fechaFin) {
}
