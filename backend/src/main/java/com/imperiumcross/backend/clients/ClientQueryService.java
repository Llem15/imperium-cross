package com.imperiumcross.backend.clients;

import java.sql.Date;
import java.sql.Types;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.List;
import java.util.Objects;
import java.util.Base64;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.SqlParameterValue;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import com.imperiumcross.backend.training.TrainingAssignmentService;
import com.imperiumcross.backend.security.AccountPassword;

@Service
public class ClientQueryService {


    private static final String FIND_ALL_SQL = """
            WITH MembresiasOrdenadas AS (
                SELECT m.id_cliente,
                       m.id_membresia,
                       m.id_plan,
                       m.fecha_inicio,
                       m.fecha_fin,
                       m.estado,
                       ROW_NUMBER() OVER (
                           PARTITION BY m.id_cliente
                           ORDER BY m.fecha_inicio DESC, m.id_membresia DESC
                       ) AS orden
                FROM dbo.Membresia m
            )
            SELECT c.id_cliente,
                   u.id_usuario,
                   u.nombres,
                   u.apellidos,
                   u.dni,
                   u.telefono,
                   u.correo,
                   CASE WHEN u.foto IS NULL THEN 0 ELSE 1 END AS tiene_foto,
                   c.fecha_nacimiento,
                   c.fecha_registro,
                   c.estado AS estado_cliente,
                   u.estado AS estado_usuario,
                   m.id_membresia,
                   m.id_plan,
                   p.nombre_plan,
                   m.fecha_inicio,
                   m.fecha_fin,
                   m.estado AS estado_membresia,
                   c.objetivo,
                   asignacion.id_rutina,
                   asignacion.nombre_rutina,
                   asignacion.id_entrenador,
                   asignacion.nombre_entrenador
            FROM dbo.Cliente c
            INNER JOIN dbo.Usuario u ON u.id_usuario = c.id_usuario
            LEFT JOIN MembresiasOrdenadas m
                ON m.id_cliente = c.id_cliente AND m.orden = 1
            LEFT JOIN dbo.PlanMembresia p ON p.id_plan = m.id_plan
            OUTER APPLY (
                SELECT TOP 1 ar.id_rutina,
                             r.nombre_rutina,
                             ar.id_entrenador,
                             CASE
                                 WHEN entrenador.id_usuario IS NULL THEN NULL
                                 ELSE CONCAT(entrenador.nombres, ' ', entrenador.apellidos)
                             END AS nombre_entrenador
                FROM dbo.AsignacionRutina ar
                INNER JOIN dbo.Rutina r ON r.id_rutina = ar.id_rutina
                LEFT JOIN dbo.Usuario entrenador ON entrenador.id_usuario = ar.id_entrenador
                WHERE ar.id_cliente = c.id_cliente AND ar.estado = 1
                ORDER BY ar.fecha_asignacion DESC, ar.id_asignacion DESC
            ) asignacion
            ORDER BY u.apellidos, u.nombres, c.id_cliente
            """;

    private static final RowMapper<ClientSummary> CLIENT_ROW_MAPPER = (rs, rowNum) -> {
        int membershipId = rs.getInt("id_membresia");
        Integer nullableMembershipId = rs.wasNull() ? null : membershipId;
        return new ClientSummary(
                rs.getInt("id_cliente"),
                rs.getInt("id_usuario"),
                rs.getString("nombres"),
                rs.getString("apellidos"),
                rs.getString("dni").trim(),
                rs.getString("telefono") == null ? null : rs.getString("telefono").trim(),
                rs.getString("correo"),
                toLocalDate(rs.getDate("fecha_nacimiento")),
                toLocalDate(rs.getDate("fecha_registro")),
                rs.getBoolean("estado_cliente"),
                rs.getBoolean("estado_usuario"),
                nullableMembershipId,
                nullableInt(rs, "id_plan"),
                rs.getString("nombre_plan"),
                toLocalDate(rs.getDate("fecha_inicio")),
                toLocalDate(rs.getDate("fecha_fin")),
                rs.getString("estado_membresia"),
                rs.getString("objetivo"),
                nullableInt(rs, "id_rutina"),
                rs.getString("nombre_rutina"),
                nullableInt(rs, "id_entrenador"),
                rs.getString("nombre_entrenador"),
                rs.getBoolean("tiene_foto"));
    };

    private final JdbcTemplate jdbcTemplate;
    private final PasswordEncoder passwordEncoder;
    private final TrainingAssignmentService trainingAssignmentService;

    public ClientQueryService(
            JdbcTemplate jdbcTemplate,
            PasswordEncoder passwordEncoder,
            TrainingAssignmentService trainingAssignmentService) {
        this.jdbcTemplate = jdbcTemplate;
        this.passwordEncoder = passwordEncoder;
        this.trainingAssignmentService = trainingAssignmentService;
    }

    public List<ClientSummary> findAll() {
        return jdbcTemplate.query(FIND_ALL_SQL, CLIENT_ROW_MAPPER);
    }

    @Transactional(isolation = Isolation.SERIALIZABLE)
    public void create(ClientRequest client) {
        try {
            ParsedPhoto photo = parsePhoto(client.foto());
            Integer roleId = jdbcTemplate.queryForObject(
                    "SELECT id_rol FROM dbo.Rol WHERE nombre_rol = ?",
                    Integer.class,
                    "Cliente");
            if (roleId == null) {
                throw new IllegalStateException("No se encontró el rol Cliente en dbo.Rol.");
            }

            Integer userId = jdbcTemplate.queryForObject("""
                    INSERT INTO dbo.Usuario
                        (nombres, apellidos, dni, telefono, correo, contrasena, id_rol, foto, tipo_foto)
                    OUTPUT INSERTED.id_usuario
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """, Integer.class,
                    client.nombres().trim(),
                    client.apellidos().trim(),
                    client.dni().trim(),
                    nullableVarchar(normalizePhone(client.telefono())),
                    client.correo().trim(),
                    passwordEncoder.encode(AccountPassword.requireInitial(client.contrasena())),
                    roleId,
                    new SqlParameterValue(Types.VARBINARY, photo.data()),
                    new SqlParameterValue(Types.VARCHAR, photo.type()));

            Integer clientId = jdbcTemplate.queryForObject("""
                    INSERT INTO dbo.Cliente (id_usuario, fecha_nacimiento, objetivo)
                    OUTPUT INSERTED.id_cliente
                    VALUES (?, ?, ?)
                    """, Integer.class,
                    Objects.requireNonNull(userId),
                    nullableDate(parseBirthDate(client.fechaNacimiento())),
                    client.objetivo().trim());
            trainingAssignmentService.assignForObjective(
                    Objects.requireNonNull(clientId),
                    client.objetivo());
        } catch (DataIntegrityViolationException exception) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "El DNI o correo ya está registrado.",
                    exception);
        }
    }

    @Transactional(isolation = Isolation.SERIALIZABLE)
    public void update(int clientId, ClientRequest client) {
        try {
            int updatedUsers = jdbcTemplate.update("""
                    UPDATE u
                    SET u.nombres = ?, u.apellidos = ?, u.dni = ?, u.telefono = ?, u.correo = ?
                    FROM dbo.Usuario u
                    INNER JOIN dbo.Cliente c ON c.id_usuario = u.id_usuario
                    WHERE c.id_cliente = ?
                    """,
                    client.nombres().trim(),
                    client.apellidos().trim(),
                    client.dni().trim(),
                    nullableVarchar(normalizePhone(client.telefono())),
                    client.correo().trim(),
                    clientId);
            if (updatedUsers == 0) throw notFound();

            if (AccountPassword.isProvided(client.contrasena())) {
                jdbcTemplate.update("""
                        UPDATE u
                        SET u.contrasena = ?
                        FROM dbo.Usuario u
                        INNER JOIN dbo.Cliente c ON c.id_usuario = u.id_usuario
                        WHERE c.id_cliente = ?
                        """,
                        passwordEncoder.encode(client.contrasena()),
                        clientId);
            }

            if (client.foto() != null) {
                ParsedPhoto photo = parsePhoto(client.foto());
                jdbcTemplate.update("""
                        UPDATE u
                        SET u.foto = ?, u.tipo_foto = ?
                        FROM dbo.Usuario u
                        INNER JOIN dbo.Cliente c ON c.id_usuario = u.id_usuario
                        WHERE c.id_cliente = ?
                        """,
                        new SqlParameterValue(Types.VARBINARY, photo.data()),
                        new SqlParameterValue(Types.VARCHAR, photo.type()),
                        clientId);
            }

            jdbcTemplate.update("""
                    UPDATE dbo.Cliente
                    SET fecha_nacimiento = ?, objetivo = ?
                    WHERE id_cliente = ?
                    """,
                    nullableDate(parseBirthDate(client.fechaNacimiento())),
                    client.objetivo().trim(),
                    clientId);
            trainingAssignmentService.assignForObjective(clientId, client.objetivo());
        } catch (DataIntegrityViolationException exception) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "El DNI o correo ya está registrado.",
                    exception);
        }
    }

    @Transactional(isolation = Isolation.SERIALIZABLE)
    public void deactivate(int clientId) {
        int updatedClients = jdbcTemplate.update(
                "UPDATE dbo.Cliente SET estado = 0 WHERE id_cliente = ?",
                clientId);
        if (updatedClients == 0) throw notFound();

        jdbcTemplate.update("""
                UPDATE dbo.Usuario
                SET estado = 0
                WHERE id_usuario = (SELECT id_usuario FROM dbo.Cliente WHERE id_cliente = ?)
                """, clientId);
        jdbcTemplate.update(
                "UPDATE dbo.AsignacionRutina SET estado = 0 WHERE id_cliente = ? AND estado = 1",
                clientId);
        // Libera la agenda: las sesiones futuras y los horarios del cliente dejan de ocupar
        // el turno del entrenador. Las sesiones pasadas se conservan como historial.
        jdbcTemplate.update("""
                UPDATE dbo.SesionEntrenamiento
                SET estado = 'Cancelada'
                WHERE id_cliente = ? AND estado = 'Reservada'
                  AND DATEADD(
                        SECOND,
                        DATEDIFF(SECOND, CONVERT(TIME, '00:00:00'), hora_inicio),
                        CONVERT(DATETIME2, fecha_sesion)
                      ) > SYSDATETIME()
                """, clientId);
        jdbcTemplate.update(
                "UPDATE dbo.ReservaEntrenamiento SET estado = 'Cancelada' WHERE id_cliente = ? AND estado = 'Activa'",
                clientId);
    }

    /**
     * Borra al cliente y todo lo suyo (usuario, membresías sin pagar, horarios, sesiones,
     * asistencias, rutina, notas y registros de nutrición). Solo si nunca pagó ni compró: si
     * tiene pagos o ventas, borrarlo cambiaría los ingresos ya registrados, así que se rechaza
     * y únicamente se puede desactivar.
     */
    @Transactional(isolation = Isolation.SERIALIZABLE)
    public void delete(int clientId) {
        List<Integer> userIds = jdbcTemplate.query(
                "SELECT id_usuario FROM dbo.Cliente WITH (UPDLOCK, HOLDLOCK) WHERE id_cliente = ?",
                (rs, rowNum) -> rs.getInt("id_usuario"),
                clientId);
        if (userIds.isEmpty()) throw notFound();
        int userId = userIds.get(0);

        Integer paidRecords = jdbcTemplate.queryForObject("""
                SELECT (SELECT COUNT(*)
                        FROM dbo.Pago p
                        INNER JOIN dbo.Membresia m ON m.id_membresia = p.id_membresia
                        WHERE m.id_cliente = ? AND p.estado_pago = 'Pagado')
                     + (SELECT COUNT(*) FROM dbo.Venta WHERE id_cliente = ?)
                """, Integer.class, clientId, clientId);
        if (paidRecords != null && paidRecords > 0) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "No se puede eliminar: este cliente tiene pagos o compras registradas y borrarlo "
                            + "cambiaría los ingresos. Puedes desactivarlo.");
        }

        jdbcTemplate.update("""
                DELETE i FROM dbo.IngredienteComida i
                INNER JOIN dbo.RegistroComida r ON r.id_registro_comida = i.id_registro_comida
                WHERE r.id_cliente = ?
                """, clientId);
        jdbcTemplate.update("DELETE FROM dbo.RegistroComida WHERE id_cliente = ?", clientId);
        jdbcTemplate.update("DELETE FROM dbo.SesionEntrenamiento WHERE id_cliente = ?", clientId);
        jdbcTemplate.update("DELETE FROM dbo.ReservaEntrenamiento WHERE id_cliente = ?", clientId);
        jdbcTemplate.update("""
                DELETE h FROM dbo.HorarioPendiente h
                INNER JOIN dbo.Membresia m ON m.id_membresia = h.id_membresia
                WHERE m.id_cliente = ?
                """, clientId);
        jdbcTemplate.update("""
                DELETE p FROM dbo.Pago p
                INNER JOIN dbo.Membresia m ON m.id_membresia = p.id_membresia
                WHERE m.id_cliente = ?
                """, clientId);
        jdbcTemplate.update("DELETE FROM dbo.Membresia WHERE id_cliente = ?", clientId);
        jdbcTemplate.update("DELETE FROM dbo.Asistencia WHERE id_cliente = ?", clientId);
        jdbcTemplate.update("DELETE FROM dbo.AsignacionRutina WHERE id_cliente = ?", clientId);
        jdbcTemplate.update("DELETE FROM dbo.NotaSeguimiento WHERE id_cliente = ?", clientId);
        jdbcTemplate.update("DELETE FROM dbo.Cliente WHERE id_cliente = ?", clientId);
        jdbcTemplate.update("DELETE FROM dbo.RecuperacionContrasena WHERE id_usuario = ?", userId);
        jdbcTemplate.update("DELETE FROM dbo.Usuario WHERE id_usuario = ?", userId);
    }

    private static final java.util.Set<String> ALLOWED_PHOTO_TYPES =
            java.util.Set.of("image/png", "image/jpeg", "image/webp", "image/gif");
    private static final int MAX_PHOTO_BYTES = 5 * 1024 * 1024;

    public record ClientPhoto(byte[] data, String type) {
    }

    private record ParsedPhoto(byte[] data, String type) {
    }

    public ClientPhoto findPhoto(int clientId) {
        List<ClientPhoto> rows = jdbcTemplate.query("""
                SELECT u.foto, u.tipo_foto
                FROM dbo.Cliente c
                INNER JOIN dbo.Usuario u ON u.id_usuario = c.id_usuario
                WHERE c.id_cliente = ? AND u.foto IS NOT NULL
                """,
                (rs, rowNum) -> new ClientPhoto(rs.getBytes("foto"), rs.getString("tipo_foto")),
                clientId);
        if (rows.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "El cliente no tiene foto.");
        }
        return rows.get(0);
    }

    private static ParsedPhoto parsePhoto(String raw) {
        if (raw == null || raw.isBlank()) return new ParsedPhoto(null, null);
        String value = raw.trim();
        int separator = value.indexOf(";base64,");
        if (!value.startsWith("data:") || separator < 0) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST, "La foto no tiene un formato válido.");
        }
        String type = value.substring(5, separator);
        if (!ALLOWED_PHOTO_TYPES.contains(type)) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST, "La foto debe ser PNG, JPG, WebP o GIF.");
        }
        byte[] data;
        try {
            data = Base64.getDecoder().decode(value.substring(separator + 8));
        } catch (IllegalArgumentException exception) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST, "La foto no se pudo leer.", exception);
        }
        if (data.length > MAX_PHOTO_BYTES) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La foto supera los 5 MB.");
        }
        return new ParsedPhoto(data, type);
    }

    private static String normalizePhone(String phone) {
        return phone == null || phone.isBlank() ? null : phone.trim();
    }

    private static SqlParameterValue nullableVarchar(String value) {
        return new SqlParameterValue(Types.VARCHAR, value);
    }

    private static SqlParameterValue nullableDate(Date value) {
        return new SqlParameterValue(Types.DATE, value);
    }

    private static Date parseBirthDate(String date) {
        if (date == null || date.isBlank()) return null;
        try {
            return Date.valueOf(LocalDate.parse(date));
        } catch (DateTimeParseException exception) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "La fecha de nacimiento no es válida.",
                    exception);
        }
    }

    private static ResponseStatusException notFound() {
        return new ResponseStatusException(HttpStatus.NOT_FOUND, "No se encontró el cliente.");
    }

    private static java.time.LocalDate toLocalDate(Date date) {
        return date == null ? null : date.toLocalDate();
    }

    private static Integer nullableInt(java.sql.ResultSet resultSet, String column)
            throws java.sql.SQLException {
        int value = resultSet.getInt(column);
        return resultSet.wasNull() ? null : value;
    }
}