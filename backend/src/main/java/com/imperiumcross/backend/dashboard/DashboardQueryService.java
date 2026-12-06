package com.imperiumcross.backend.dashboard;

import java.math.BigDecimal;
import java.sql.Date;
import java.time.YearMonth;
import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

@Service
public class DashboardQueryService {

    private static final String INCOME_SQL = """
            SELECT anio, mes, SUM(total) AS total
            FROM (
                SELECT YEAR(fecha_pago) AS anio, MONTH(fecha_pago) AS mes, monto AS total
                FROM dbo.Pago
                WHERE estado_pago = 'Pagado'
                  AND fecha_pago >= DATEADD(MONTH, -11, DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1))
                UNION ALL
                SELECT YEAR(fecha_venta), MONTH(fecha_venta), total
                FROM dbo.Venta
                WHERE fecha_venta >= DATEADD(MONTH, -11, DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1))
            ) ingresos
            GROUP BY anio, mes
            ORDER BY anio, mes
            """;

    /** Lo más reciente del mes elegido (entre ? y ?, fin exclusivo). */
    private static final String ACTIVITY_SQL = """
            SELECT TOP 6 titulo, detalle, fecha
            FROM (
                SELECT 'Nuevo cliente' AS titulo,
                       CONCAT(u.nombres, ' ', u.apellidos) AS detalle,
                       CAST(c.fecha_registro AS DATETIME2) AS fecha
                FROM dbo.Cliente c
                INNER JOIN dbo.Usuario u ON u.id_usuario = c.id_usuario
                UNION ALL
                SELECT 'Pago registrado',
                       CONCAT(u.nombres, ' ', u.apellidos, ' - ', pl.nombre_plan, ' (', pg.metodo_pago, ')'),
                       CAST(pg.fecha_pago AS DATETIME2)
                FROM dbo.Pago pg
                INNER JOIN dbo.Membresia m ON m.id_membresia = pg.id_membresia
                INNER JOIN dbo.Cliente c ON c.id_cliente = m.id_cliente
                INNER JOIN dbo.Usuario u ON u.id_usuario = c.id_usuario
                INNER JOIN dbo.PlanMembresia pl ON pl.id_plan = m.id_plan
                WHERE pg.estado_pago = 'Pagado'
                UNION ALL
                SELECT 'Venta registrada',
                       CONCAT(COALESCE(NULLIF(LTRIM(RTRIM(CONCAT(u.nombres, ' ', u.apellidos))), ''), 'Venta en mostrador'),
                              ' - S/ ', CONVERT(VARCHAR(20), v.total)),
                       CAST(v.fecha_venta AS DATETIME2)
                FROM dbo.Venta v
                LEFT JOIN dbo.Cliente c ON c.id_cliente = v.id_cliente
                LEFT JOIN dbo.Usuario u ON u.id_usuario = c.id_usuario
                UNION ALL
                SELECT 'Rutina asignada',
                       CONCAT(u.nombres, ' ', u.apellidos),
                       CAST(ar.fecha_asignacion AS DATETIME2)
                FROM dbo.AsignacionRutina ar
                INNER JOIN dbo.Cliente c ON c.id_cliente = ar.id_cliente
                INNER JOIN dbo.Usuario u ON u.id_usuario = c.id_usuario
            ) actividad
            WHERE fecha >= ? AND fecha < ?
            ORDER BY fecha DESC
            """;

    private static final String DETAIL_SQL = """
            SELECT
                (SELECT COALESCE(SUM(monto), 0) FROM dbo.Pago
                 WHERE estado_pago = 'Pagado' AND fecha_pago >= ? AND fecha_pago < ?) AS matriculas,
                (SELECT COALESCE(SUM(total), 0) FROM dbo.Venta
                 WHERE fecha_venta >= ? AND fecha_venta < ?) AS ventas_total,
                (SELECT COUNT(*) FROM dbo.Pago
                 WHERE estado_pago = 'Pagado' AND fecha_pago >= ? AND fecha_pago < ?) AS pagos,
                (SELECT COUNT(*) FROM dbo.Venta
                 WHERE fecha_venta >= ? AND fecha_venta < ?) AS ventas,
                (SELECT COUNT(*) FROM dbo.Cliente
                 WHERE fecha_registro >= ? AND fecha_registro < ?) AS nuevos_clientes,
                (SELECT COUNT(*) FROM dbo.Membresia
                 WHERE estado <> 'Cancelada' AND fecha_inicio >= ? AND fecha_inicio < ?) AS nuevas_membresias,
                (SELECT COUNT(*) FROM dbo.Asistencia
                 WHERE fecha_hora >= ? AND fecha_hora < ?) AS asistencias
            """;

    private static final String METHODS_SQL = """
            SELECT metodo_pago, COUNT(*) AS cantidad, SUM(monto) AS total
            FROM dbo.Pago
            WHERE estado_pago = 'Pagado' AND fecha_pago >= ? AND fecha_pago < ?
            GROUP BY metodo_pago
            ORDER BY total DESC
            """;

    private final JdbcTemplate jdbcTemplate;

    public DashboardQueryService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public DashboardSummary summary(YearMonth month) {
        Date start = Date.valueOf(month.atDay(1));
        Date end = Date.valueOf(month.plusMonths(1).atDay(1));

        List<DashboardSummary.MonthlyIncome> income = jdbcTemplate.query(
                INCOME_SQL,
                (rs, rowNum) -> new DashboardSummary.MonthlyIncome(
                        rs.getInt("anio"), rs.getInt("mes"), rs.getBigDecimal("total")));
        List<DashboardSummary.Activity> activity = jdbcTemplate.query(
                ACTIVITY_SQL,
                (rs, rowNum) -> new DashboardSummary.Activity(
                        rs.getString("titulo"),
                        rs.getString("detalle"),
                        rs.getTimestamp("fecha").toLocalDateTime().toString()),
                start, end);
        List<DashboardSummary.MethodTotal> methods = jdbcTemplate.query(
                METHODS_SQL,
                (rs, rowNum) -> new DashboardSummary.MethodTotal(
                        rs.getString("metodo_pago"), rs.getInt("cantidad"), rs.getBigDecimal("total")),
                start, end);
        DashboardSummary.MonthDetail detail = jdbcTemplate.queryForObject(
                DETAIL_SQL,
                (rs, rowNum) -> new DashboardSummary.MonthDetail(
                        month.getYear(),
                        month.getMonthValue(),
                        money(rs.getBigDecimal("matriculas")),
                        money(rs.getBigDecimal("ventas_total")),
                        rs.getInt("pagos"),
                        rs.getInt("ventas"),
                        rs.getInt("nuevos_clientes"),
                        rs.getInt("nuevas_membresias"),
                        rs.getInt("asistencias"),
                        methods),
                start, end, start, end, start, end, start, end, start, end, start, end, start, end);
        return new DashboardSummary(income, activity, detail);
    }

    private static BigDecimal money(BigDecimal value) {
        return value == null ? BigDecimal.ZERO : value;
    }
}
