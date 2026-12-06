package com.imperiumcross.backend.portal;

import java.time.LocalDate;

/** Nota de seguimiento (dbo.NotaSeguimiento) vista por el socio. */
public record MemberNote(int idNota, LocalDate fecha, String nota, String entrenador) {
}
