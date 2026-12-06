package com.imperiumcross.backend.portal;

import java.sql.Date;
import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

/**
 * Clientes y notas de seguimiento del entrenador autenticado. Un entrenador solo ve y anota
 * a los clientes que tienen una asignación de rutina activa con él.
 */
@Service
public class TrainerPortalService {

    private final JdbcTemplate jdbcTemplate;

    public TrainerPortalService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    /** Momento de inicio de una sesión (fecha + hora) como DATETIME2, para comparar con ahora. */
    private static final String SESSION_START = """
            DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME, '00:00:00'), s.hora_inicio),
                    CONVERT(DATETIME2, s.fecha_sesion))""";

    /**
     * Sesiones de este entrenador que ya empezaron y siguen sin marcar (últimos 30 días): el
     * entrenador indica si el cliente asistió o no.
     */
    public List<TrainerSession> sessionsToMark(int trainerId) {
        return jdbcTemplate.query("""
                SELECT s.id_sesion, s.fecha_sesion, s.hora_inicio, s.id_cliente,
                       CONCAT(u.nombres, ' ', u.apellidos) AS cliente,
                       pm.nombre_plan
                FROM dbo.SesionEntrenamiento s
                INNER JOIN dbo.ReservaEntrenamiento r ON r.id_reserva = s.id_reserva
                INNER JOIN dbo.Membresia m ON m.id_membresia = r.id_membresia
                INNER JOIN dbo.PlanMembresia pm ON pm.id_plan = m.id_plan
                INNER JOIN dbo.Cliente c ON c.id_cliente = s.id_cliente
                INNER JOIN dbo.Usuario u ON u.id_usuario = c.id_usuario
                WHERE s.id_entrenador = ?
                  AND s.estado = 'Reservada'
                  AND %s <= SYSDATETIME()
                  AND s.fecha_sesion >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))
                ORDER BY s.fecha_sesion DESC, s.hora_inicio DESC
                """.formatted(SESSION_START),
                (rs, rowNum) -> new TrainerSession(
                        rs.getInt("id_sesion"),
                        rs.getDate("fecha_sesion").toLocalDate(),
                        rs.getTime("hora_inicio").toLocalTime(),
                        rs.getInt("id_cliente"),
                        rs.getString("cliente"),
                        rs.getString("nombre_plan")),
                trainerId);
    }

    /**
     * Marca una sesión ya empezada como Completada (asistió) o Ausente (no asistió). Si asistió,
     * cuenta como su asistencia del día (salvo que Recepción ya la haya registrado).
     */
    @Transactional
    public void markAttendance(int trainerId, int sessionId, boolean attended) {
        List<Integer> clients = jdbcTemplate.query("""
                SELECT s.id_cliente
                FROM dbo.SesionEntrenamiento s WITH (UPDLOCK, HOLDLOCK)
                WHERE s.id_sesion = ? AND s.id_entrenador = ?
                """, (rs, rowNum) -> rs.getInt("id_cliente"), sessionId, trainerId);
        if (clients.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Esa sesión no es tuya.");
        }
        int updated = jdbcTemplate.update("""
                UPDATE s SET estado = ?
                FROM dbo.SesionEntrenamiento s
                WHERE s.id_sesion = ? AND s.estado = 'Reservada' AND %s <= SYSDATETIME()
                """.formatted(SESSION_START),
                attended ? "Completada" : "Ausente",
                sessionId);
        if (updated == 0) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "Esta sesión ya fue marcada o todavía no empieza.");
        }
        if (attended) {
            jdbcTemplate.update("""
                    INSERT INTO dbo.Asistencia (id_cliente, fecha_hora, tipo_registro)
                    SELECT s.id_cliente, %s, 'Sesion'
                    FROM dbo.SesionEntrenamiento s
                    WHERE s.id_sesion = ?
                      AND NOT EXISTS (
                          SELECT 1 FROM dbo.Asistencia a WITH (UPDLOCK, HOLDLOCK)
                          WHERE a.id_cliente = s.id_cliente
                            AND CAST(a.fecha_hora AS DATE) = s.fecha_sesion)
                    """.formatted(SESSION_START),
                    sessionId);
        }
    }

    /** Sesiones reservadas con este entrenador en los próximos {@code days} días (incluye hoy). */
    public List<TrainerSession> upcomingSessions(int trainerId, int days) {
        return jdbcTemplate.query("""
                SELECT s.id_sesion, s.fecha_sesion, s.hora_inicio, s.id_cliente,
                       CONCAT(u.nombres, ' ', u.apellidos) AS cliente,
                       pm.nombre_plan
                FROM dbo.SesionEntrenamiento s
                INNER JOIN dbo.ReservaEntrenamiento r ON r.id_reserva = s.id_reserva
                INNER JOIN dbo.Membresia m ON m.id_membresia = r.id_membresia
                INNER JOIN dbo.PlanMembresia pm ON pm.id_plan = m.id_plan
                INNER JOIN dbo.Cliente c ON c.id_cliente = s.id_cliente
                INNER JOIN dbo.Usuario u ON u.id_usuario = c.id_usuario
                WHERE s.id_entrenador = ?
                  AND s.estado = 'Reservada'
                  AND s.fecha_sesion BETWEEN CAST(GETDATE() AS DATE)
                                         AND DATEADD(DAY, ?, CAST(GETDATE() AS DATE))
                ORDER BY s.fecha_sesion, s.hora_inicio
                """,
                (rs, rowNum) -> new TrainerSession(
                        rs.getInt("id_sesion"),
                        rs.getDate("fecha_sesion").toLocalDate(),
                        rs.getTime("hora_inicio").toLocalTime(),
                        rs.getInt("id_cliente"),
                        rs.getString("cliente"),
                        rs.getString("nombre_plan")),
                trainerId,
                days);
    }

    public List<TrainerClient> clients(int trainerId) {
        return jdbcTemplate.query("""
                SELECT c.id_cliente, u.nombres, u.apellidos, u.correo, u.telefono, c.objetivo,
                       r.nombre_rutina,
                       mem.nombre_plan, mem.estado_efectivo, mem.fecha_fin,
                       nota.fecha AS ultima_nota_fecha, nota.nota AS ultima_nota
                FROM dbo.AsignacionRutina ar
                INNER JOIN dbo.Cliente c ON c.id_cliente = ar.id_cliente
                INNER JOIN dbo.Usuario u ON u.id_usuario = c.id_usuario
                INNER JOIN dbo.Rutina r ON r.id_rutina = ar.id_rutina
                OUTER APPLY (
                    SELECT TOP 1 p.nombre_plan, m.fecha_fin,
                           CASE
                               WHEN m.estado IN ('Activa', 'Programada')
                                    AND m.fecha_fin < CAST(GETDATE() AS DATE) THEN 'Vencida'
                               WHEN m.estado = 'Programada'
                                    AND m.fecha_inicio <= CAST(GETDATE() AS DATE) THEN 'Activa'
                               ELSE m.estado
                           END AS estado_efectivo
                    FROM dbo.Membresia m
                    INNER JOIN dbo.PlanMembresia p ON p.id_plan = m.id_plan
                    WHERE m.id_cliente = c.id_cliente AND m.estado <> 'Cancelada'
                    ORDER BY m.fecha_inicio DESC, m.id_membresia DESC
                ) mem
                OUTER APPLY (
                    SELECT TOP 1 n.fecha, n.nota
                    FROM dbo.NotaSeguimiento n
                    WHERE n.id_cliente = c.id_cliente
                    ORDER BY n.fecha DESC, n.id_nota DESC
                ) nota
                WHERE ar.id_entrenador = ? AND ar.estado = 1 AND c.estado = 1 AND u.estado = 1
                ORDER BY u.nombres, u.apellidos
                """,
                (rs, rowNum) -> {
                    Date end = rs.getDate("fecha_fin");
                    Date lastNote = rs.getDate("ultima_nota_fecha");
                    return new TrainerClient(
                            rs.getInt("id_cliente"),
                            rs.getString("nombres"),
                            rs.getString("apellidos"),
                            rs.getString("correo"),
                            trim(rs.getString("telefono")),
                            rs.getString("objetivo"),
                            rs.getString("nombre_rutina"),
                            rs.getString("nombre_plan"),
                            rs.getString("estado_efectivo"),
                            end == null ? null : end.toLocalDate(),
                            lastNote == null ? null : lastNote.toLocalDate(),
                            rs.getString("ultima_nota"));
                },
                trainerId);
    }

    public List<TrackingNote> notes(int trainerId, int clientId) {
        requireAssigned(trainerId, clientId);
        return jdbcTemplate.query("""
                SELECT n.id_nota, n.id_cliente, n.fecha, n.nota, n.id_entrenador,
                       CONCAT(e.nombres, ' ', e.apellidos) AS entrenador
                FROM dbo.NotaSeguimiento n
                INNER JOIN dbo.Usuario e ON e.id_usuario = n.id_entrenador
                WHERE n.id_cliente = ?
                ORDER BY n.fecha DESC, n.id_nota DESC
                """,
                (rs, rowNum) -> new TrackingNote(
                        rs.getInt("id_nota"),
                        rs.getInt("id_cliente"),
                        rs.getDate("fecha").toLocalDate(),
                        rs.getString("nota"),
                        rs.getString("entrenador"),
                        rs.getInt("id_entrenador") == trainerId),
                clientId);
    }

    @Transactional
    public TrackingNote addNote(int trainerId, int clientId, TrackingNoteRequest request) {
        requireAssigned(trainerId, clientId);
        Integer noteId = jdbcTemplate.queryForObject("""
                INSERT INTO dbo.NotaSeguimiento (id_cliente, id_entrenador, fecha, nota)
                OUTPUT INSERTED.id_nota
                VALUES (?, ?, ?, ?)
                """,
                Integer.class,
                clientId, trainerId, Date.valueOf(request.fecha()), request.nota().trim());
        return findOwnNote(trainerId, noteId == null ? 0 : noteId);
    }

    @Transactional
    public TrackingNote updateNote(int trainerId, int noteId, TrackingNoteRequest request) {
        TrackingNote existing = findOwnNote(trainerId, noteId);
        requireAssigned(trainerId, existing.idCliente());
        jdbcTemplate.update("""
                UPDATE dbo.NotaSeguimiento SET fecha = ?, nota = ?
                WHERE id_nota = ? AND id_entrenador = ?
                """,
                Date.valueOf(request.fecha()), request.nota().trim(), noteId, trainerId);
        return findOwnNote(trainerId, noteId);
    }

    private TrackingNote findOwnNote(int trainerId, int noteId) {
        List<TrackingNote> rows = jdbcTemplate.query("""
                SELECT n.id_nota, n.id_cliente, n.fecha, n.nota,
                       CONCAT(e.nombres, ' ', e.apellidos) AS entrenador
                FROM dbo.NotaSeguimiento n
                INNER JOIN dbo.Usuario e ON e.id_usuario = n.id_entrenador
                WHERE n.id_nota = ? AND n.id_entrenador = ?
                """,
                (rs, rowNum) -> new TrackingNote(
                        rs.getInt("id_nota"),
                        rs.getInt("id_cliente"),
                        rs.getDate("fecha").toLocalDate(),
                        rs.getString("nota"),
                        rs.getString("entrenador"),
                        true),
                noteId, trainerId);
        if (rows.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "No se encontró la nota.");
        }
        return rows.get(0);
    }

    private void requireAssigned(int trainerId, int clientId) {
        Integer count = jdbcTemplate.queryForObject("""
                SELECT COUNT(*) FROM dbo.AsignacionRutina
                WHERE id_entrenador = ? AND id_cliente = ? AND estado = 1
                """, Integer.class, trainerId, clientId);
        if (count == null || count == 0) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Ese cliente no está asignado a ti.");
        }
    }

    private static String trim(String value) {
        return value == null ? null : value.trim();
    }
}
