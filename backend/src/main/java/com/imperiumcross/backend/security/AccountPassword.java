package com.imperiumcross.backend.security;

import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

/**
 * Contraseña que Administración o Recepción asigna al crear una cuenta (obligatoria) o al
 * restablecerla desde "Editar" (opcional). Misma regla que la inscripción pública.
 */
public final class AccountPassword {

    /** Vacío o 8 a 72 caracteres con al menos una letra y un número. */
    public static final String PATTERN = "^$|^(?=.*\\p{L})(?=.*\\d).{8,72}$";
    public static final String MESSAGE = "Usa al menos 8 caracteres, con letras y números.";

    private AccountPassword() {
    }

    public static boolean isProvided(String password) {
        return password != null && !password.isBlank();
    }

    public static String requireInitial(String password) {
        if (!isProvided(password)) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Asigna una contraseña inicial para que la persona pueda iniciar sesión.");
        }
        return password;
    }
}
