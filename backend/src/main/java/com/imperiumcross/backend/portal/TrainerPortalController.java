package com.imperiumcross.backend.portal;

import java.util.List;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Positive;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.imperiumcross.backend.security.DatabaseUserPrincipal;

/** Endpoints del entrenador sobre sus clientes asignados (solo rol Entrenador). */
@RestController
@RequestMapping("/api/entrenador")
@Validated
public class TrainerPortalController {

    private final TrainerPortalService trainerPortalService;

    public TrainerPortalController(TrainerPortalService trainerPortalService) {
        this.trainerPortalService = trainerPortalService;
    }

    @GetMapping("/clientes")
    public List<TrainerClient> clients(@AuthenticationPrincipal DatabaseUserPrincipal user) {
        return trainerPortalService.clients(user.userId());
    }

    /** Agenda de las próximas dos semanas, a partir de las reservas de los socios. */
    @GetMapping("/sesiones")
    public List<TrainerSession> sessions(@AuthenticationPrincipal DatabaseUserPrincipal user) {
        return trainerPortalService.upcomingSessions(user.userId(), 14);
    }

    /** Sesiones que ya empezaron y falta marcar si el cliente asistió. */
    @GetMapping("/sesiones/por-marcar")
    public List<TrainerSession> sessionsToMark(@AuthenticationPrincipal DatabaseUserPrincipal user) {
        return trainerPortalService.sessionsToMark(user.userId());
    }

    @PostMapping("/sesiones/{idSesion}/asistencia")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void markAttendance(
            @AuthenticationPrincipal DatabaseUserPrincipal user,
            @PathVariable @Positive int idSesion,
            @Valid @RequestBody SessionAttendanceRequest request) {
        trainerPortalService.markAttendance(user.userId(), idSesion, request.asistio());
    }

    @GetMapping("/clientes/{idCliente}/seguimiento")
    public List<TrackingNote> notes(
            @AuthenticationPrincipal DatabaseUserPrincipal user,
            @PathVariable @Positive int idCliente) {
        return trainerPortalService.notes(user.userId(), idCliente);
    }

    @PostMapping("/clientes/{idCliente}/seguimiento")
    @ResponseStatus(HttpStatus.CREATED)
    public TrackingNote addNote(
            @AuthenticationPrincipal DatabaseUserPrincipal user,
            @PathVariable @Positive int idCliente,
            @Valid @RequestBody TrackingNoteRequest request) {
        return trainerPortalService.addNote(user.userId(), idCliente, request);
    }

    @PutMapping("/seguimiento/{idNota}")
    public TrackingNote updateNote(
            @AuthenticationPrincipal DatabaseUserPrincipal user,
            @PathVariable @Positive int idNota,
            @Valid @RequestBody TrackingNoteRequest request) {
        return trainerPortalService.updateNote(user.userId(), idNota, request);
    }
}
