package com.imperiumcross.backend.clients;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalTime;
import java.util.List;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentMatchers;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.server.ResponseStatusException;

import com.imperiumcross.backend.scheduling.TrainingReservationQueryService;
import com.imperiumcross.backend.scheduling.TrainingReservationRequest;
import com.imperiumcross.backend.training.TrainingAssignmentService;

@ExtendWith(MockitoExtension.class)
class InscriptionServiceTest {

    @Mock
    private JdbcTemplate jdbcTemplate;

    @Mock
    private PasswordEncoder passwordEncoder;

    @Mock
    private TrainingAssignmentService trainingAssignmentService;

    @Mock
    private MembershipQueryService membershipQueryService;

    @Mock
    private TrainingReservationQueryService reservationService;

    @InjectMocks
    private InscriptionService inscriptionService;

    @Test
    void confirmsThePaymentAndReservesTheChosenSchedules() throws SQLException {
        stubPlan("Plan Premium", 2);
        when(jdbcTemplate.queryForObject(
                anyString(),
                eq(Integer.class),
                any(Object[].class)))
                .thenAnswer(invocation -> {
                    String sql = invocation.getArgument(0);
                    if (sql.startsWith("SELECT COUNT(*)")) return 0;
                    if (sql.contains("SELECT id_rol")) return 2;
                    if (sql.contains("INSERT INTO dbo.Usuario")) return 10;
                    if (sql.contains("INSERT INTO dbo.Cliente")) return 20;
                    if (sql.contains("SELECT id_membresia")) return 33;
                    throw new AssertionError(sql);
                });
        when(passwordEncoder.encode("Lucia2026")).thenReturn("hashed-password");
        when(membershipQueryService.create(new MembershipRequest(20, 5, "Yape"), "482061"))
                .thenReturn(51);

        InscriptionResponse response = inscriptionService.register(request(
                "premium",
                "Yape",
                "482061",
                List.of(
                        new InscriptionSchedule(1, LocalTime.of(18, 0)),
                        new InscriptionSchedule(3, LocalTime.of(7, 0)))));

        assertEquals(new InscriptionResponse(51, "482061", "Pagado", 2), response);
        verify(membershipQueryService).confirmPayment(51);
        verify(reservationService).create(new TrainingReservationRequest(33, 1, LocalTime.of(18, 0)));
        verify(reservationService).create(new TrainingReservationRequest(33, 3, LocalTime.of(7, 0)));
    }

    @Test
    void rejectsMoreSessionsThanThePlanIncludesBeforeCreatingTheUser() throws SQLException {
        stubPlan("Plan Básico", 1);

        ResponseStatusException error = assertThrows(ResponseStatusException.class,
                () -> inscriptionService.register(request(
                        "basico",
                        "Tarjeta",
                        "730914",
                        List.of(
                                new InscriptionSchedule(1, LocalTime.of(18, 0)),
                                new InscriptionSchedule(2, LocalTime.of(18, 0))))));

        assertEquals(HttpStatus.BAD_REQUEST, error.getStatusCode());
        assertEquals("El Plan Básico incluye hasta 1 sesión por semana.", error.getReason());
        verify(passwordEncoder, never()).encode(anyString());
        verifyNoInteractions(reservationService);
    }

    @Test
    void requiresASchedule() {
        ResponseStatusException error = assertThrows(ResponseStatusException.class,
                () -> inscriptionService.register(request("pro", "Tarjeta", "730914", List.of())));

        assertEquals(HttpStatus.BAD_REQUEST, error.getStatusCode());
        verifyNoInteractions(membershipQueryService, reservationService);
    }

    @Test
    void cashInscriptionKeepsTheSchedulesPendingUntilThePaymentIsConfirmed() throws SQLException {
        stubPlan("Plan Premium", 2);
        when(jdbcTemplate.queryForObject(
                anyString(),
                eq(Integer.class),
                any(Object[].class)))
                .thenAnswer(invocation -> {
                    String sql = invocation.getArgument(0);
                    if (sql.contains("SELECT id_rol")) return 2;
                    if (sql.contains("INSERT INTO dbo.Usuario")) return 10;
                    if (sql.contains("INSERT INTO dbo.Cliente")) return 20;
                    if (sql.contains("SELECT id_membresia")) return 33;
                    throw new AssertionError(sql);
                });
        when(passwordEncoder.encode("Lucia2026")).thenReturn("hashed-password");
        when(membershipQueryService.create(any(MembershipRequest.class), anyString())).thenReturn(52);
        List<InscriptionSchedule> schedules = List.of(new InscriptionSchedule(5, LocalTime.of(18, 0)));

        InscriptionResponse response = inscriptionService.register(request("premium", "Efectivo", "", schedules));

        assertEquals(new InscriptionResponse(52, null, "Pendiente", 0), response);
        verify(membershipQueryService).savePendingSchedules(33, schedules);
        verify(membershipQueryService, never()).confirmPayment(52);
        verifyNoInteractions(reservationService);
    }

    @Test
    void mapsDatabasePlanNamesToFormKeys() {
        assertEquals("basico", InscriptionService.planKey("Plan Básico"));
        assertEquals("premium", InscriptionService.planKey("Plan Premium"));
        assertEquals("pro", InscriptionService.planKey(" plan PRO "));
    }

    private void stubPlan(String name, int weeklySessions) throws SQLException {
        ResultSet row = mock(ResultSet.class);
        when(row.getInt("id_plan")).thenReturn(5);
        when(row.getString("nombre_plan")).thenReturn(name);
        when(row.getInt("horas_entrenamiento_semana")).thenReturn(weeklySessions);
        when(jdbcTemplate.query(
                anyString(),
                ArgumentMatchers.<RowMapper<Object>>any(),
                any(Object[].class)))
                .thenAnswer(invocation -> {
                    RowMapper<Object> mapper = invocation.getArgument(1);
                    return List.of(mapper.mapRow(row, 0));
                });
    }

    private static InscriptionRequest request(
            String plan,
            String method,
            String approvalCode,
            List<InscriptionSchedule> schedules) {
        return new InscriptionRequest(
                "Lucía",
                "Quispe Huamán",
                "47283915",
                "987654321",
                "lucia.quispe@gmail.com",
                "Lucia2026",
                "Fuerza",
                plan,
                method,
                approvalCode,
                schedules);
    }
}
