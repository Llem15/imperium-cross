package com.imperiumcross.backend.clients;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.validation.annotation.Validated;

@RestController
@RequestMapping("/api/inscripciones")
@Validated
public class InscriptionController {

    private final InscriptionService inscriptionService;

    public InscriptionController(InscriptionService inscriptionService) {
        this.inscriptionService = inscriptionService;
    }

    /** Público: el formulario de inscripción muestra solo horarios con cupo real. */
    @GetMapping("/opciones")
    public InscriptionOptions options() {
        return inscriptionService.options();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public InscriptionResponse register(@Valid @RequestBody InscriptionRequest request) {
        return inscriptionService.register(request);
    }
}