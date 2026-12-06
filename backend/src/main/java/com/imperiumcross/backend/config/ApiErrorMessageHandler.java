package com.imperiumcross.backend.config;

import org.springframework.http.ProblemDetail;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.server.ResponseStatusException;

/**
 * Devuelve el mensaje de negocio de cada ResponseStatusException ("El DNI o correo ya está
 * registrado.", "No hay stock suficiente…") en el campo "detail", que es el que muestra el
 * frontend. Sin esto, Spring Boot oculta el mensaje y la pantalla solo ve "HTTP 409".
 */
@RestControllerAdvice
public class ApiErrorMessageHandler {

    @ExceptionHandler(ResponseStatusException.class)
    public ProblemDetail handleResponseStatus(ResponseStatusException exception) {
        ProblemDetail problem = ProblemDetail.forStatus(exception.getStatusCode());
        String reason = exception.getReason();
        if (reason != null && !reason.isBlank()) problem.setDetail(reason);
        return problem;
    }
}
