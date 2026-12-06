package com.imperiumcross.backend.dashboard;

import java.math.BigDecimal;
import java.util.List;

/**
 * Resumen del panel de Administración: ingresos de los últimos 12 meses y, del mes elegido,
 * su detalle y su actividad.
 */
public record DashboardSummary(
        List<MonthlyIncome> ingresosMensuales,
        List<Activity> actividad,
        MonthDetail detalle) {

    public record MonthlyIncome(int anio, int mes, BigDecimal total) {
    }

    public record Activity(String titulo, String detalle, String fecha) {
    }

    /** Lo que pasó en el mes elegido: de dónde vino el dinero y cuánto movimiento hubo. */
    public record MonthDetail(
            int anio,
            int mes,
            BigDecimal ingresosMatriculas,
            BigDecimal ingresosVentas,
            int pagos,
            int ventas,
            int nuevosClientes,
            int nuevasMembresias,
            int asistencias,
            List<MethodTotal> metodosPago) {
    }

    public record MethodTotal(String metodo, int cantidad, BigDecimal total) {
    }
}
