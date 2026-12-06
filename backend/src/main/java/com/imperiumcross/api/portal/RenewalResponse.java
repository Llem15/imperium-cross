package com.imperiumcross.api.portal;

import java.time.LocalDate;

public record RenewalResponse(int idPago, String codigoAprobacion, LocalDate fechaInicio, LocalDate fechaFin) {
}
