package com.imperiumcross.backend.security.recovery;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.MailException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Component;
import org.springframework.web.util.HtmlUtils;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;

/**
 * Envía el correo de "Olvidé mi contraseña" con Gmail (spring.mail.*). Si falta la contraseña de
 * aplicación, no se envía nada y el enlace queda en el log para poder probar en local.
 */
@Component
public class PasswordResetMailer {

    private static final Logger log = LoggerFactory.getLogger(PasswordResetMailer.class);

    private final ObjectProvider<JavaMailSender> mailSender;
    private final String from;
    private final String fromName;
    private final String password;
    private final String frontendUrl;

    public PasswordResetMailer(
            ObjectProvider<JavaMailSender> mailSender,
            @Value("${spring.mail.username:}") String from,
            @Value("${app.mail.from-name:Imperium Cross}") String fromName,
            @Value("${spring.mail.password:}") String password,
            @Value("${app.frontend-url:http://localhost:3000}") String frontendUrl) {
        this.mailSender = mailSender;
        this.from = from;
        this.fromName = fromName;
        this.password = password;
        this.frontendUrl = frontendUrl.replaceAll("/+$", "");
    }

    public void send(String to, String firstName, String token, int validMinutes) {
        String link = frontendUrl + "/restablecer?token=" + URLEncoder.encode(token, StandardCharsets.UTF_8);
        JavaMailSender sender = mailSender.getIfAvailable();
        if (sender == null || from.isBlank() || password.isBlank()) {
            log.warn("Correo sin configurar (MAIL_PASSWORD). Enlace de recuperación para {}: {}", to, link);
            return;
        }
        try {
            MimeMessage message = sender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, StandardCharsets.UTF_8.name());
            helper.setFrom(from, fromName);
            helper.setTo(to);
            helper.setSubject("Restablece tu contraseña de Imperium Cross");
            helper.setText(plainText(firstName, link, validMinutes), html(firstName, link, validMinutes));
            sender.send(message);
            log.info("Correo de recuperación enviado a {}", to);
        } catch (MailException | MessagingException | java.io.UnsupportedEncodingException exception) {
            // No se revela al usuario: la respuesta es la misma exista o no la cuenta.
            log.error("No se pudo enviar el correo de recuperación a {}", to, exception);
        }
    }

    static String plainText(String firstName, String link, int validMinutes) {
        return """
                Hola %s:

                Recibimos una solicitud para restablecer la contraseña de tu cuenta de Imperium Cross.
                Abre este enlace para crear una nueva (vence en %d minutos y solo se puede usar una vez):

                %s

                Si no fuiste tú, ignora este correo: tu contraseña actual sigue funcionando.

                Imperium Cross
                """.formatted(firstName, validMinutes, link);
    }

    static String html(String firstName, String link, int validMinutes) {
        String name = HtmlUtils.htmlEscape(firstName);
        String href = HtmlUtils.htmlEscape(link);
        return """
                <div style="font-family:Arial,Helvetica,sans-serif;max-width:520px;margin:0 auto;color:#111">
                  <h2 style="margin:0 0 16px;color:#b5121b">Imperium Cross</h2>
                  <p>Hola %s:</p>
                  <p>Recibimos una solicitud para restablecer la contraseña de tu cuenta.</p>
                  <p style="margin:28px 0">
                    <a href="%s" style="background:#d71920;color:#fff;padding:12px 22px;border-radius:8px;
                       text-decoration:none;font-weight:bold;display:inline-block">Crear nueva contraseña</a>
                  </p>
                  <p style="font-size:13px;color:#555">El enlace vence en %d minutos y solo se puede usar una vez.
                     Si no fuiste tú, ignora este correo: tu contraseña actual sigue funcionando.</p>
                </div>
                """.formatted(name, href, validMinutes);
    }
}
