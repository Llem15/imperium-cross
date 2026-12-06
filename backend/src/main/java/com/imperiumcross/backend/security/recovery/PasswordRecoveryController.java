package com.imperiumcross.backend.security.recovery;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** Público: solicitar el enlace de recuperación y fijar la nueva contraseña con él. */
@RestController
@RequestMapping("/api/auth/recuperacion")
public class PasswordRecoveryController {

    static final String SENT_MESSAGE =
            "Si el correo está registrado, te enviamos un enlace para restablecer tu contraseña.";

    private final PasswordRecoveryService recoveryService;

    public PasswordRecoveryController(PasswordRecoveryService recoveryService) {
        this.recoveryService = recoveryService;
    }

    @PostMapping("/solicitar")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public RecoveryMessage request(@Valid @RequestBody RecoveryRequest request) {
        recoveryService.requestReset(request.correo());
        return new RecoveryMessage(SENT_MESSAGE);
    }

    @PostMapping("/restablecer")
    public RecoveryMessage reset(@Valid @RequestBody ResetRequest request) {
        recoveryService.resetPassword(request.token(), request.contrasena());
        return new RecoveryMessage("Tu contraseña se actualizó. Ya puedes iniciar sesión.");
    }

    public record RecoveryRequest(@NotBlank @Email @Size(max = 50) String correo) {
    }

    public record ResetRequest(
            @NotBlank @Size(max = 100) String token,
            @NotBlank @Pattern(regexp = "^(?=.*\\p{L})(?=.*\\d).{8,72}$",
                    message = "Usa al menos 8 caracteres, con letras y números.") String contrasena) {
    }

    public record RecoveryMessage(String mensaje) {
    }
}
