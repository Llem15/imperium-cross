package com.imperiumcross.backend.security.recovery;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.HexFormat;
import java.util.List;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.web.server.ResponseStatusException;

/**
 * "Olvidé mi contraseña" sobre dbo.RecuperacionContrasena (script 09). El enlace lleva un token
 * aleatorio; en la base solo se guarda su hash SHA-256, vence a los pocos minutos y se usa una vez.
 */
@Service
public class PasswordRecoveryService {

    static final String INVALID_LINK = "El enlace no es válido o ya expiró. Solicita uno nuevo.";

    private static final SecureRandom RANDOM = new SecureRandom();

    private final JdbcTemplate jdbcTemplate;
    private final PasswordEncoder passwordEncoder;
    private final PasswordResetMailer mailer;
    private final TransactionTemplate transaction;
    private final int validMinutes;

    public PasswordRecoveryService(
            JdbcTemplate jdbcTemplate,
            PasswordEncoder passwordEncoder,
            PasswordResetMailer mailer,
            PlatformTransactionManager transactionManager,
            @Value("${app.password-reset.minutes:30}") int validMinutes) {
        this.jdbcTemplate = jdbcTemplate;
        this.passwordEncoder = passwordEncoder;
        this.mailer = mailer;
        this.transaction = new TransactionTemplate(transactionManager);
        this.validMinutes = validMinutes;
    }

    /**
     * Si el correo pertenece a una cuenta activa, crea un enlace y lo envía. No informa si la cuenta
     * existe (la respuesta es siempre la misma) y limita a una solicitud por minuto por cuenta.
     */
    public void requestReset(String email) {
        String token = newToken();
        Recipient recipient = transaction.execute(status -> {
            List<Recipient> users = jdbcTemplate.query("""
                    SELECT id_usuario, nombres, correo FROM dbo.Usuario
                    WHERE correo = ? AND estado = 1
                    """,
                    (rs, rowNum) -> new Recipient(
                            rs.getInt("id_usuario"), rs.getString("nombres"), rs.getString("correo")),
                    email.trim());
            if (users.isEmpty()) return null;
            Recipient user = users.get(0);
            Integer recent = jdbcTemplate.queryForObject("""
                    SELECT COUNT(*) FROM dbo.RecuperacionContrasena
                    WHERE id_usuario = ? AND creado > DATEADD(MINUTE, -1, SYSDATETIME())
                    """, Integer.class, user.id());
            if (recent != null && recent > 0) return null;

            // Un enlace nuevo invalida los anteriores que no se usaron.
            jdbcTemplate.update(
                    "UPDATE dbo.RecuperacionContrasena SET usado = 1 WHERE id_usuario = ? AND usado = 0",
                    user.id());
            jdbcTemplate.update("""
                    INSERT INTO dbo.RecuperacionContrasena (id_usuario, token_hash, expira, usado, creado)
                    VALUES (?, ?, DATEADD(MINUTE, ?, SYSDATETIME()), 0, SYSDATETIME())
                    """, user.id(), hash(token), validMinutes);
            return user;
        });
        if (recipient != null) {
            mailer.send(recipient.email(), recipient.firstName(), token, validMinutes);
        }
    }

    /** Cambia la contraseña con un enlace vigente y no usado; después el enlace deja de servir. */
    public void resetPassword(String token, String newPassword) {
        transaction.executeWithoutResult(status -> {
            List<Integer> users = jdbcTemplate.query("""
                    SELECT r.id_usuario
                    FROM dbo.RecuperacionContrasena r WITH (UPDLOCK, HOLDLOCK)
                    INNER JOIN dbo.Usuario u ON u.id_usuario = r.id_usuario
                    WHERE r.token_hash = ? AND r.usado = 0 AND r.expira > SYSDATETIME() AND u.estado = 1
                    """,
                    (rs, rowNum) -> rs.getInt("id_usuario"),
                    hash(token.trim()));
            if (users.isEmpty()) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, INVALID_LINK);
            }
            int userId = users.get(0);
            jdbcTemplate.update(
                    "UPDATE dbo.Usuario SET contrasena = ? WHERE id_usuario = ?",
                    passwordEncoder.encode(newPassword),
                    userId);
            jdbcTemplate.update(
                    "UPDATE dbo.RecuperacionContrasena SET usado = 1 WHERE id_usuario = ? AND usado = 0",
                    userId);
        });
    }

    /** 32 bytes aleatorios en Base64 URL (43 caracteres), aptos para ir en el enlace. */
    static String newToken() {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    /** SHA-256 en hexadecimal (64 caracteres), el formato de RecuperacionContrasena.token_hash. */
    static String hash(String token) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(token.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException exception) {
            throw new IllegalStateException("SHA-256 no está disponible.", exception);
        }
    }

    private record Recipient(int id, String firstName, String email) {
    }
}
