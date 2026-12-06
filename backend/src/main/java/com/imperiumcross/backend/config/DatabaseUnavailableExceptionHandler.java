package com.imperiumcross.backend.config;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessResourceFailureException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.transaction.CannotCreateTransactionException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

/**
 * Responde 503 con un mensaje legible cuando no hay conexión con SQL Server (credenciales
 * faltantes o incorrectas, servicio detenido...). La causa técnica solo se escribe en el log.
 */
@RestControllerAdvice
public class DatabaseUnavailableExceptionHandler {

    static final String MESSAGE =
            "La base de datos no está disponible. Inténtalo nuevamente en unos minutos.";

    private static final Logger log = LoggerFactory.getLogger(DatabaseUnavailableExceptionHandler.class);

    // Con @Transactional el fallo de conexión llega como CannotCreateTransactionException;
    // sin transacción, como CannotGetJdbcConnectionException (subclase de DataAccessResourceFailure).
    @ExceptionHandler({DataAccessResourceFailureException.class, CannotCreateTransactionException.class})
    public ProblemDetail handleDatabaseUnavailable(Exception exception) {
        log.error("No se pudo conectar con la base de datos", exception);
        ProblemDetail problem = ProblemDetail.forStatusAndDetail(HttpStatus.SERVICE_UNAVAILABLE, MESSAGE);
        problem.setTitle("Base de datos no disponible");
        return problem;
    }
}
