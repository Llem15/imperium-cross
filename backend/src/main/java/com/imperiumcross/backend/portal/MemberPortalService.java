package com.imperiumcross.backend.portal;

import java.sql.Date;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.List;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.imperiumcross.backend.clients.MembershipQueryService;
import com.imperiumcross.backend.clients.MembershipRequest;
import com.imperiumcross.backend.training.ClientRoutine;
import com.imperiumcross.backend.training.ClientRoutineService;

/**
 * Consultas del socio sobre sus propios datos. El cliente siempre se obtiene del usuario
 * autenticado; nunca se recibe un id de cliente desde el navegador.
 */
@Service
public class MemberPortalService {

    /** Estado efectivo: una membresía Programada que ya empezó cuenta como Activa, y una Activa vencida como Vencida. */
    private static final String EFFECTIVE_STATUS = """
            CASE
                WHEN m.estado IN ('Activa', 'Programada') AND m.fecha_fin < CAST(GETDATE() AS DATE) THEN 'Vencida'
                WHEN m.estado = 'Programada' AND m.fecha_inicio <= CAST(GETDATE() AS DATE) THEN 'Activa'
                ELSE m.estado
            END
            """;

    private final JdbcTemplate jdbcTemplate;
    private final ClientRoutineService clientRoutineService;
    private final MembershipQueryService membershipQueryService;

    public MemberPortalService(
            JdbcTemplate jdbcTemplate,
            ClientRoutineService clientRoutineService,
            MembershipQueryService membershipQueryService) {
        this.jdbcTemplate = jdbcTemplate;
        this.clientRoutineService = clientRoutineService;
        this.membershipQueryService = membershipQueryService;
    }

    public MemberProfile profile(int userId) {
        int clientId = clientIdFor(userId);
        MemberProfile.Membership membership = currentMembership(clientId);

        List<MemberProfile> rows = jdbcTemplate.query("""
                SELECT c.id_cliente, u.nombres, u.apellidos, u.correo, u.telefono, u.dni,
                       c.objetivo, c.fecha_registro,
                       CASE WHEN u.foto IS NULL THEN 0 ELSE 1 END AS tiene_foto,
                       (SELECT COUNT(*) FROM dbo.Asistencia a
                        WHERE a.id_cliente = c.id_cliente
                          AND a.fecha_hora >= DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)) AS asistencias_mes,
                       (SELECT COUNT(*) FROM dbo.Asistencia a WHERE a.id_cliente = c.id_cliente) AS asistencias_total,
                       (SELECT MAX(CAST(a.fecha_hora AS DATE)) FROM dbo.Asistencia a
                        WHERE a.id_cliente = c.id_cliente) AS ultima_asistencia
                FROM dbo.Cliente c
                INNER JOIN dbo.Usuario u ON u.id_usuario = c.id_usuario
                WHERE c.id_cliente = ?
                """,
                (rs, rowNum) -> {
                    Date lastVisit = rs.getDate("ultima_asistencia");
                    return new MemberProfile(
                            rs.getInt("id_cliente"),
                            rs.getString("nombres"),
                            rs.getString("apellidos"),
                            rs.getString("correo"),
                            trim(rs.getString("telefono")),
                            trim(rs.getString("dni")),
                            rs.getString("objetivo"),
                            rs.getDate("fecha_registro").toLocalDate(),
                            rs.getInt("tiene_foto") == 1,
                            membership,
                            trainer(clientId),
                            rs.getInt("asistencias_mes"),
                            rs.getInt("asistencias_total"),
                            lastVisit == null ? null : lastVisit.toLocalDate());
                },
                clientId);
        return rows.get(0);
    }

    /** Entrenador de la rutina activa, con sus datos de contacto. */
    private MemberProfile.Trainer trainer(int clientId) {
        List<MemberProfile.Trainer> rows = jdbcTemplate.query("""
                SELECT TOP 1 CONCAT(e.nombres, ' ', e.apellidos) AS nombre, e.correo, e.telefono,
                       r.nombre_rutina, ar.fecha_asignacion
                FROM dbo.AsignacionRutina ar
                INNER JOIN dbo.Usuario e ON e.id_usuario = ar.id_entrenador
                INNER JOIN dbo.Rutina r ON r.id_rutina = ar.id_rutina
                WHERE ar.id_cliente = ? AND ar.estado = 1
                ORDER BY ar.fecha_asignacion DESC, ar.id_asignacion DESC
                """,
                (rs, rowNum) -> new MemberProfile.Trainer(
                        rs.getString("nombre"),
                        rs.getString("correo"),
                        trim(rs.getString("telefono")),
                        rs.getString("nombre_rutina"),
                        rs.getDate("fecha_asignacion").toLocalDate()),
                clientId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    /** Foto del entrenador de la rutina activa del socio. */
    public record TrainerPhoto(byte[] data, String type) {
    }

    /** Foto del entrenador asignado al socio, o null si no tiene entrenador o foto. */
    public TrainerPhoto trainerPhoto(int userId) {
        int clientId = clientIdFor(userId);
        List<TrainerPhoto> rows = jdbcTemplate.query("""
                SELECT TOP 1 e.foto, e.tipo_foto
                FROM dbo.AsignacionRutina ar
                INNER JOIN dbo.Usuario e ON e.id_usuario = ar.id_entrenador
                WHERE ar.id_cliente = ? AND ar.estado = 1
                  AND e.foto IS NOT NULL AND e.tipo_foto IS NOT NULL
                ORDER BY ar.fecha_asignacion DESC, ar.id_asignacion DESC
                """,
                (rs, rowNum) -> new TrainerPhoto(rs.getBytes("foto"), rs.getString("tipo_foto")),
                clientId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    /** Notas de seguimiento que los entrenadores dejaron al socio, de la más reciente a la más antigua. */
    public List<MemberNote> notes(int userId) {
        int clientId = clientIdFor(userId);
        return jdbcTemplate.query("""
                SELECT n.id_nota, n.fecha, n.nota, CONCAT(e.nombres, ' ', e.apellidos) AS entrenador
                FROM dbo.NotaSeguimiento n
                INNER JOIN dbo.Usuario e ON e.id_usuario = n.id_entrenador
                WHERE n.id_cliente = ?
                ORDER BY n.fecha DESC, n.id_nota DESC
                """,
                (rs, rowNum) -> new MemberNote(
                        rs.getInt("id_nota"),
                        rs.getDate("fecha").toLocalDate(),
                        rs.getString("nota"),
                        rs.getString("entrenador")),
                clientId);
    }

    public List<MemberPayment> payments(int userId) {
        int clientId = clientIdFor(userId);
        return jdbcTemplate.query("""
                SELECT pg.id_pago, pg.fecha_pago, p.nombre_plan, pg.monto, pg.metodo_pago,
                       pg.estado_pago, pg.codigo_operacion, m.fecha_inicio, m.fecha_fin
                FROM dbo.Pago pg
                INNER JOIN dbo.Membresia m ON m.id_membresia = pg.id_membresia
                INNER JOIN dbo.PlanMembresia p ON p.id_plan = m.id_plan
                WHERE m.id_cliente = ?
                ORDER BY pg.fecha_pago DESC, pg.id_pago DESC
                """,
                (rs, rowNum) -> {
                    Timestamp paidAt = rs.getTimestamp("fecha_pago");
                    return new MemberPayment(
                            rs.getInt("id_pago"),
                            paidAt == null ? null : paidAt.toLocalDateTime(),
                            rs.getString("nombre_plan"),
                            rs.getBigDecimal("monto"),
                            rs.getString("metodo_pago"),
                            rs.getString("estado_pago"),
                            rs.getString("codigo_operacion"),
                            rs.getDate("fecha_inicio").toLocalDate(),
                            rs.getDate("fecha_fin").toLocalDate());
                },
                clientId);
    }

    /** Horarios activos reservados en la inscripción o por recepción, con la próxima sesión. */
    public List<MemberSchedule> schedule(int userId) {
        int clientId = clientIdFor(userId);
        return jdbcTemplate.query("""
                SELECT r.id_reserva, r.dia_semana, r.hora_inicio,
                       CONCAT(e.nombres, ' ', e.apellidos) AS entrenador,
                       proxima.fecha_sesion AS proxima_sesion,
                       proxima.pendientes
                FROM dbo.ReservaEntrenamiento r
                INNER JOIN dbo.Usuario e ON e.id_usuario = r.id_entrenador
                OUTER APPLY (
                    SELECT MIN(s.fecha_sesion) AS fecha_sesion, COUNT(*) AS pendientes
                    FROM dbo.SesionEntrenamiento s
                    WHERE s.id_reserva = r.id_reserva
                      AND s.estado = 'Reservada'
                      AND s.fecha_sesion >= CAST(GETDATE() AS DATE)
                ) proxima
                WHERE r.id_cliente = ? AND r.estado = 'Activa'
                  AND r.fecha_fin >= CAST(GETDATE() AS DATE)
                ORDER BY r.dia_semana, r.hora_inicio
                """,
                (rs, rowNum) -> {
                    Date next = rs.getDate("proxima_sesion");
                    return new MemberSchedule(
                            rs.getInt("id_reserva"),
                            rs.getInt("dia_semana"),
                            rs.getTime("hora_inicio").toLocalTime(),
                            rs.getString("entrenador"),
                            next == null ? null : next.toLocalDate(),
                            rs.getInt("pendientes"));
                },
                clientId);
    }

    public ClientRoutine routine(int userId) {
        return clientRoutineService.findByClient(clientIdFor(userId));
    }

    /**
     * Renueva el plan actual del socio. Si la membresía vigente aún no vence, la nueva empieza
     * el día siguiente al vencimiento (queda Programada); si ya venció, empieza hoy.
     */
    @Transactional(isolation = Isolation.SERIALIZABLE)
    public RenewalResponse renew(int userId, RenewalRequest request) {
        int clientId = clientIdFor(userId);

        Integer waiting = jdbcTemplate.queryForObject("""
                SELECT COUNT(*) FROM dbo.Membresia
                WHERE id_cliente = ?
                  AND (estado = 'Pendiente'
                       OR (estado = 'Programada' AND fecha_inicio > CAST(GETDATE() AS DATE)))
                """, Integer.class, clientId);
        if (waiting != null && waiting > 0) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "Ya tienes una renovación programada o un pago pendiente. Consúltalo en recepción.");
        }

        MemberProfile.Membership current = currentMembership(clientId);
        if (current == null) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT, "Aún no tienes una membresía para renovar. Acércate a recepción.");
        }
        if (!current.planActivo()) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT, "Tu plan ya no está disponible. Elige otro plan en recepción.");
        }
        if (approvalCodeExists(request.codigoAprobacion())) {
            throw duplicateApprovalCode(null);
        }

        LocalDate start = membershipQueryService.nextStartDate(clientId);

        try {
            int paymentId = membershipQueryService.create(
                    new MembershipRequest(clientId, current.idPlan(), request.metodoPago()),
                    request.codigoAprobacion(),
                    start);
            membershipQueryService.confirmPayment(paymentId);
            return new RenewalResponse(
                    paymentId, request.codigoAprobacion(), start, start.plusDays(current.duracionDias()));
        } catch (DataIntegrityViolationException exception) {
            throw duplicateApprovalCode(exception);
        }
    }

    private MemberProfile.Membership currentMembership(int clientId) {
        List<MemberProfile.Membership> rows = jdbcTemplate.query("""
                SELECT TOP 1 m.id_membresia, m.id_plan, p.nombre_plan, p.precio, p.duracion_dias,
                       p.estado AS plan_activo, m.fecha_inicio, m.fecha_fin,
                       """ + EFFECTIVE_STATUS + """
                       AS estado_efectivo
                FROM dbo.Membresia m
                INNER JOIN dbo.PlanMembresia p ON p.id_plan = m.id_plan
                WHERE m.id_cliente = ? AND m.estado <> 'Cancelada'
                ORDER BY CASE WHEN m.fecha_inicio <= CAST(GETDATE() AS DATE)
                                   AND m.fecha_fin >= CAST(GETDATE() AS DATE)
                                   AND m.estado IN ('Activa', 'Programada') THEN 0 ELSE 1 END,
                         m.fecha_inicio DESC, m.id_membresia DESC
                """,
                (rs, rowNum) -> new MemberProfile.Membership(
                        rs.getInt("id_membresia"),
                        rs.getInt("id_plan"),
                        rs.getString("nombre_plan"),
                        rs.getBigDecimal("precio"),
                        rs.getInt("duracion_dias"),
                        rs.getBoolean("plan_activo"),
                        rs.getDate("fecha_inicio").toLocalDate(),
                        rs.getDate("fecha_fin").toLocalDate(),
                        rs.getString("estado_efectivo")),
                clientId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private int clientIdFor(int userId) {
        List<Integer> ids = jdbcTemplate.query("""
                SELECT TOP 1 c.id_cliente
                FROM dbo.Cliente c
                INNER JOIN dbo.Usuario u ON u.id_usuario = c.id_usuario
                WHERE c.id_usuario = ? AND c.estado = 1 AND u.estado = 1
                """,
                (rs, rowNum) -> rs.getInt("id_cliente"),
                userId);
        if (ids.isEmpty()) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN, "Tu cuenta no tiene un registro de cliente activo.");
        }
        return ids.get(0);
    }

    private boolean approvalCodeExists(String code) {
        Integer count = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM dbo.Pago WHERE codigo_operacion = ?", Integer.class, code);
        return count != null && count > 0;
    }

    private static ResponseStatusException duplicateApprovalCode(Throwable cause) {
        return new ResponseStatusException(
                HttpStatus.CONFLICT,
                "Ese código ya está registrado. Ingresa otro código de 6 dígitos.",
                cause);
    }

    private static String trim(String value) {
        return value == null ? null : value.trim();
    }
}
