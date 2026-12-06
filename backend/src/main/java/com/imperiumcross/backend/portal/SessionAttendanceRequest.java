package com.imperiumcross.backend.portal;

import jakarta.validation.constraints.NotNull;

/** Lo que marca el entrenador en una sesión: si el cliente asistió o no. */
public record SessionAttendanceRequest(@NotNull Boolean asistio) {
}
