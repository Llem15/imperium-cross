package com.imperiumcross.backend.portal;

import java.util.List;

import jakarta.validation.Valid;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.imperiumcross.backend.security.DatabaseUserPrincipal;
import com.imperiumcross.backend.training.ClientRoutine;

/** Endpoints del socio sobre sus propios datos (solo rol Cliente). */
@RestController
@RequestMapping("/api/socio")
@Validated
public class MemberPortalController {

    private final MemberPortalService memberPortalService;

    public MemberPortalController(MemberPortalService memberPortalService) {
        this.memberPortalService = memberPortalService;
    }

    @GetMapping("/perfil")
    public MemberProfile profile(@AuthenticationPrincipal DatabaseUserPrincipal user) {
        return memberPortalService.profile(user.userId());
    }

    /** Foto del entrenador asignado; 204 si no tiene (el perfil muestra sus iniciales). */
    @GetMapping("/entrenador/foto")
    public ResponseEntity<byte[]> trainerPhoto(@AuthenticationPrincipal DatabaseUserPrincipal user) {
        MemberPortalService.TrainerPhoto photo = memberPortalService.trainerPhoto(user.userId());
        if (photo == null) return ResponseEntity.noContent().build();
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(photo.type()))
                .cacheControl(CacheControl.noCache())
                .body(photo.data());
    }

    @GetMapping("/notas")
    public List<MemberNote> notes(@AuthenticationPrincipal DatabaseUserPrincipal user) {
        return memberPortalService.notes(user.userId());
    }

    @GetMapping("/pagos")
    public List<MemberPayment> payments(@AuthenticationPrincipal DatabaseUserPrincipal user) {
        return memberPortalService.payments(user.userId());
    }

    @GetMapping("/horarios")
    public List<MemberSchedule> schedule(@AuthenticationPrincipal DatabaseUserPrincipal user) {
        return memberPortalService.schedule(user.userId());
    }

    @GetMapping("/rutina")
    public ClientRoutine routine(@AuthenticationPrincipal DatabaseUserPrincipal user) {
        return memberPortalService.routine(user.userId());
    }

    @PostMapping("/renovacion")
    @ResponseStatus(HttpStatus.CREATED)
    public RenewalResponse renew(
            @AuthenticationPrincipal DatabaseUserPrincipal user,
            @Valid @RequestBody RenewalRequest request) {
        return memberPortalService.renew(user.userId(), request);
    }
}
