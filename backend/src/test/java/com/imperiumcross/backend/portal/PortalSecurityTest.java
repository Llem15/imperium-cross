package com.imperiumcross.backend.portal;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.Base64;
import java.util.List;
import java.util.Map;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.test.web.servlet.MockMvc;

import com.imperiumcross.backend.sales.SaleController;
import com.imperiumcross.backend.sales.SaleReceipt;
import com.imperiumcross.backend.sales.SaleService;
import com.imperiumcross.backend.security.DatabaseUserDetailsPasswordService;
import com.imperiumcross.backend.security.DatabaseUserDetailsService;
import com.imperiumcross.backend.security.DatabaseUserPrincipal;
import com.imperiumcross.backend.security.LegacyAwareBcryptPasswordEncoder;
import com.imperiumcross.backend.security.SecurityConfiguration;

/** Reglas de acceso de /api/socio, /api/entrenador y /api/ventas con la SecurityConfiguration real. */
@WebMvcTest(controllers = {MemberPortalController.class, TrainerPortalController.class, SaleController.class})
@Import({SecurityConfiguration.class, PortalSecurityTest.TestBeans.class})
class PortalSecurityTest {

    // CONTRASEÑA FALSA SOLO PARA PRUEBAS.
    private static final String PASSWORD = "clave-de-prueba";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private MemberPortalService memberPortalService;

    @Autowired
    private TrainerPortalService trainerPortalService;

    @Autowired
    private SaleService saleService;

    @BeforeEach
    void reset() {
        Mockito.reset(memberPortalService, trainerPortalService, saleService);
    }

    @Test
    void memberEndpointsUseTheAuthenticatedMemberAndRejectOtherRoles() throws Exception {
        Mockito.when(memberPortalService.payments(10)).thenReturn(List.of());

        mockMvc.perform(get("/api/socio/pagos")).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/socio/pagos").header(HttpHeaders.AUTHORIZATION, basic("socio@test")))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/socio/pagos").header(HttpHeaders.AUTHORIZATION, basic("entrenador@test")))
                .andExpect(status().isForbidden());
        Mockito.verify(memberPortalService).payments(10);
    }

    @Test
    void renewalValidatesTheApprovalCode() throws Exception {
        mockMvc.perform(post("/api/socio/renovacion")
                        .header(HttpHeaders.AUTHORIZATION, basic("socio@test"))
                        .contentType("application/json")
                        .content("{\"metodoPago\":\"Yape\",\"codigoAprobacion\":\"12\"}"))
                .andExpect(status().isBadRequest());
        mockMvc.perform(post("/api/socio/renovacion")
                        .header(HttpHeaders.AUTHORIZATION, basic("socio@test"))
                        .contentType("application/json")
                        .content("{\"metodoPago\":\"Efectivo\",\"codigoAprobacion\":\"123456\"}"))
                .andExpect(status().isBadRequest());
        Mockito.verifyNoInteractions(memberPortalService);
    }

    @Test
    void trainerEndpointsAreOnlyForTrainers() throws Exception {
        Mockito.when(trainerPortalService.clients(3)).thenReturn(List.of());

        mockMvc.perform(get("/api/entrenador/clientes").header(HttpHeaders.AUTHORIZATION, basic("entrenador@test")))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/entrenador/clientes").header(HttpHeaders.AUTHORIZATION, basic("socio@test")))
                .andExpect(status().isForbidden());
        mockMvc.perform(post("/api/entrenador/clientes/1/seguimiento")
                        .header(HttpHeaders.AUTHORIZATION, basic("entrenador@test"))
                        .contentType("application/json")
                        .content("{\"fecha\":\"" + LocalDate.now().plusDays(1) + "\",\"nota\":\"Bien\"}"))
                .andExpect(status().isBadRequest());
        Mockito.verify(trainerPortalService).clients(3);
    }

    @Test
    void schedulesAreVisibleOnlyToTheirOwnRole() throws Exception {
        Mockito.when(memberPortalService.schedule(10)).thenReturn(List.of(new MemberSchedule(
                1, 1, java.time.LocalTime.of(19, 0), "Pedro Navarro", LocalDate.now(), 5)));
        Mockito.when(trainerPortalService.upcomingSessions(3, 14)).thenReturn(List.of());

        mockMvc.perform(get("/api/socio/horarios").header(HttpHeaders.AUTHORIZATION, basic("socio@test")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].entrenador").value("Pedro Navarro"));
        mockMvc.perform(get("/api/socio/horarios").header(HttpHeaders.AUTHORIZATION, basic("entrenador@test")))
                .andExpect(status().isForbidden());
        mockMvc.perform(get("/api/entrenador/sesiones").header(HttpHeaders.AUTHORIZATION, basic("entrenador@test")))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/entrenador/sesiones").header(HttpHeaders.AUTHORIZATION, basic("socio@test")))
                .andExpect(status().isForbidden());
        Mockito.verify(memberPortalService).schedule(10);
        Mockito.verify(trainerPortalService).upcomingSessions(3, 14);
    }

    @Test
    void membersReadOnlyTheirOwnTrainerNotes() throws Exception {
        Mockito.when(memberPortalService.notes(10)).thenReturn(List.of(
                new MemberNote(1, LocalDate.now(), "Buen avance en sentadilla", "Pedro Navarro")));

        mockMvc.perform(get("/api/socio/notas").header(HttpHeaders.AUTHORIZATION, basic("socio@test")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].nota").value("Buen avance en sentadilla"));
        mockMvc.perform(get("/api/socio/notas").header(HttpHeaders.AUTHORIZATION, basic("entrenador@test")))
                .andExpect(status().isForbidden());
        Mockito.verify(memberPortalService).notes(10);
    }

    @Test
    void membersSeeTheirTrainerPhotoOrNoContent() throws Exception {
        Mockito.when(memberPortalService.trainerPhoto(10)).thenReturn(
                new MemberPortalService.TrainerPhoto(new byte[] {1, 2, 3}, "image/png"));
        mockMvc.perform(get("/api/socio/entrenador/foto").header(HttpHeaders.AUTHORIZATION, basic("socio@test")))
                .andExpect(status().isOk());

        Mockito.when(memberPortalService.trainerPhoto(10)).thenReturn(null);
        mockMvc.perform(get("/api/socio/entrenador/foto").header(HttpHeaders.AUTHORIZATION, basic("socio@test")))
                .andExpect(status().isNoContent());
        mockMvc.perform(get("/api/socio/entrenador/foto").header(HttpHeaders.AUTHORIZATION, basic("entrenador@test")))
                .andExpect(status().isForbidden());
    }

    @Test
    void onlyTheTrainerMarksAttendanceOfTheirOwnSessions() throws Exception {
        Mockito.when(trainerPortalService.sessionsToMark(3)).thenReturn(List.of());

        mockMvc.perform(get("/api/entrenador/sesiones/por-marcar")
                        .header(HttpHeaders.AUTHORIZATION, basic("entrenador@test")))
                .andExpect(status().isOk());
        mockMvc.perform(post("/api/entrenador/sesiones/7/asistencia")
                        .header(HttpHeaders.AUTHORIZATION, basic("entrenador@test"))
                        .contentType("application/json")
                        .content("{\"asistio\":true}"))
                .andExpect(status().isNoContent());
        mockMvc.perform(post("/api/entrenador/sesiones/7/asistencia")
                        .header(HttpHeaders.AUTHORIZATION, basic("entrenador@test"))
                        .contentType("application/json")
                        .content("{}"))
                .andExpect(status().isBadRequest());
        mockMvc.perform(post("/api/entrenador/sesiones/7/asistencia")
                        .header(HttpHeaders.AUTHORIZATION, basic("socio@test"))
                        .contentType("application/json")
                        .content("{\"asistio\":true}"))
                .andExpect(status().isForbidden());
        Mockito.verify(trainerPortalService).sessionsToMark(3);
        Mockito.verify(trainerPortalService).markAttendance(3, 7, true);
        Mockito.verifyNoMoreInteractions(trainerPortalService);
    }

    @Test
    void salesAreRegisteredByTheAuthenticatedReceptionist() throws Exception {
        Mockito.when(saleService.create(Mockito.any(), Mockito.eq(2)))
                .thenReturn(new SaleReceipt(7, "B001", 1, java.math.BigDecimal.TEN));
        String sale = "{\"metodoPago\":\"Efectivo\",\"lineas\":[{\"idProducto\":1,\"cantidad\":1}]}";

        mockMvc.perform(post("/api/ventas")
                        .header(HttpHeaders.AUTHORIZATION, basic("recepcion@test"))
                        .contentType("application/json")
                        .content(sale))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.idVenta").value(7));
        mockMvc.perform(post("/api/ventas")
                        .header(HttpHeaders.AUTHORIZATION, basic("socio@test"))
                        .contentType("application/json")
                        .content(sale))
                .andExpect(status().isForbidden());
        Mockito.verify(saleService).create(Mockito.any(), Mockito.eq(2));
    }

    private static String basic(String user) {
        String token = user + ":" + PASSWORD;
        return "Basic " + Base64.getEncoder().encodeToString(token.getBytes(StandardCharsets.UTF_8));
    }

    @TestConfiguration
    @EnableWebSecurity
    static class TestBeans {

        private static final String PASSWORD_HASH = new LegacyAwareBcryptPasswordEncoder().encode(PASSWORD);

        private static final Map<String, Object[]> USERS = Map.of(
                "socio@test", new Object[] {10, "ROLE_MEMBER"},
                "recepcion@test", new Object[] {2, "ROLE_RECEPTION"},
                "entrenador@test", new Object[] {3, "ROLE_TRAINER"});

        @Bean
        DatabaseUserDetailsService databaseUserDetailsService() {
            return new DatabaseUserDetailsService(null) {
                @Override
                public UserDetails loadUserByUsername(String email) {
                    Object[] user = USERS.get(email);
                    if (user == null) throw new UsernameNotFoundException("Credenciales inválidas.");
                    return new DatabaseUserPrincipal((int) user[0], email, PASSWORD_HASH, (String) user[1], true);
                }
            };
        }

        @Bean
        DatabaseUserDetailsPasswordService databaseUserDetailsPasswordService() {
            return new DatabaseUserDetailsPasswordService(null) {
                @Override
                public UserDetails updatePassword(UserDetails user, String newEncodedPassword) {
                    return user;
                }
            };
        }

        @Bean
        MemberPortalService memberPortalService() {
            return Mockito.mock(MemberPortalService.class);
        }

        @Bean
        TrainerPortalService trainerPortalService() {
            return Mockito.mock(TrainerPortalService.class);
        }

        @Bean
        SaleService saleService() {
            return Mockito.mock(SaleService.class);
        }
    }
}
