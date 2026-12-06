package com.imperiumcross.backend.portal;

import java.time.LocalDate;

public record TrackingNote(int idNota, int idCliente, LocalDate fecha, String nota, String entrenador, boolean propia) {
}
