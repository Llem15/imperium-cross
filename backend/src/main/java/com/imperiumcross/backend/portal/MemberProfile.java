package com.imperiumcross.backend.portal;

import java.math.BigDecimal;
import java.time.LocalDate;

/** Datos del socio autenticado para /socio/perfil y /socio/pagos. */
public record MemberProfile(
        int idCliente,
        String nombres,
        String apellidos,
        String correo,
        String telefono,
        String dni,
        String objetivo,
        LocalDate fechaRegistro,
        boolean tieneFoto,
        Membership membresia,
        Trainer entrenador,
        int asistenciasMes,
        int asistenciasTotal,
        LocalDate ultimaAsistencia) {

    /** Entrenador de la rutina activa del socio; null si aún no tiene uno. */
    public record Trainer(
            String nombre,
            String correo,
            String telefono,
            String rutina,
            LocalDate desde) {
    }

    /** Membresía vigente o más reciente; null si el socio nunca tuvo una. */
    public record Membership(
            int idMembresia,
            int idPlan,
            String nombrePlan,
            BigDecimal precio,
            int duracionDias,
            boolean planActivo,
            LocalDate fechaInicio,
            LocalDate fechaFin,
            String estado) {
    }
}
