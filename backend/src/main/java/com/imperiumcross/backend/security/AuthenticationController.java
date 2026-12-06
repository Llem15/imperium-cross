package com.imperiumcross.backend.security;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
public class AuthenticationController {

    @GetMapping("/me")
    public AuthenticatedUserResponse currentUser(@AuthenticationPrincipal DatabaseUserPrincipal user) {
        return new AuthenticatedUserResponse(user.getUsername(), user.role(), user.fullName());
    }

    /** `nombre` alimenta la cabecera del panel con el usuario real que inició sesión. */
    public record AuthenticatedUserResponse(String email, String role, String nombre) {
    }
}
