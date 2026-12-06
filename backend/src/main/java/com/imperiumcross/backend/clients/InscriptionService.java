package com.imperiumcross.backend.clients;

import java.text.Normalizer;
import java.time.LocalDate;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.imperiumcross.backend.scheduling.TrainingReservationQueryService;
import com.imperiumcross.backend.scheduling.TrainingReservationRequest;
import com.imperiumcross.backend.training.TrainingAssignmentService;

@Service
public class InscriptionService {

    private static final int DEFAULT_MEMBERSHIP_DAYS = 30;

    private final JdbcTemplate jdbcTemplate;
    private final PasswordEncoder passwordEncoder;
    private final TrainingAssignmentService trainingAssignmentService;
    private final MembershipQueryService membershipQueryService;
    private final TrainingReservationQueryService reservationService;

    public InscriptionService(
            JdbcTemplate jdbcTemplate,
            PasswordEncoder passwordEncoder,
            TrainingAssignmentService trainingAssignmentService,
            MembershipQueryService membershipQueryService,
            TrainingReservationQueryService reservationService) {
        this.jdbcTemplate = jdbcTemplate;
        this.passwordEncoder = passwordEncoder;
        this.trainingAssignmentService = trainingAssignmentService;
        this.membershipQueryService = membershipQueryService;
        this.reservationService = reservationService;
    }

    /** Horarios con cupo en HorarioEntrenador y sesiones semanales de cada plan activo. */
    public InscriptionOptions options() {
        List<PlanRow> plans = jdbcTemplate.query("""
                SELECT nombre_plan, horas_entrenamiento_semana, duracion_dias
                FROM dbo.PlanMembresia
                WHERE estado = 1
                """,
                (rs, rowNum) -> new PlanRow(
                        rs.getString("nombre_plan"),
                        rs.getInt("horas_entrenamiento_semana"),
                        rs.getInt("duracion_dias")));
        Map<String, Integer> sessionsByPlan = new LinkedHashMap<>();
        for (String key : List.of("basico", "premium", "pro")) {
            plans.stream()
                    .filter(plan -> planKey(plan.name()).equals(key))
                    .findFirst()
                    .ifPresent(plan -> sessionsByPlan.put(key, plan.weeklySessions()));
        }
        int days = plans.stream().mapToInt(PlanRow::durationDays).max().orElse(DEFAULT_MEMBERSHIP_DAYS);
        LocalDate today = LocalDate.now();
        return new InscriptionOptions(
                reservationService.findOpenSlots(today, today.plusDays(days)),
                sessionsByPlan);
    }

    @Transactional(isolation = Isolation.SERIALIZABLE)
    public InscriptionResponse register(InscriptionRequest request) {
        boolean cashPayment = "Efectivo".equals(request.metodoPago());
        String approvalCode = request.codigoAprobacion();
        if (!cashPayment && (approvalCode == null || !approvalCode.matches("\\d{6}"))) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Ingresa un código de aprobación de 6 dígitos.");
        }
        if (!cashPayment && approvalCodeExists(approvalCode)) {
            throw duplicateApprovalCode();
        }
        List<InscriptionSchedule> schedules = request.horarios();
        if (schedules.isEmpty()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Elige al menos un horario de entrenamiento.");
        }
        if (new HashSet<>(schedules.stream().map(InscriptionSchedule::diaSemana).toList()).size()
                != schedules.size()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Elige como máximo un horario por día.");
        }

        try {
            List<PlanChoice> planChoices = jdbcTemplate.query("""
                    SELECT id_plan, nombre_plan, horas_entrenamiento_semana
                    FROM dbo.PlanMembresia
                    WHERE estado = 1 AND nombre_plan COLLATE Latin1_General_CI_AI LIKE ?
                    """,
                    (rs, rowNum) -> new PlanChoice(
                            rs.getInt("id_plan"),
                            rs.getString("nombre_plan"),
                            rs.getInt("horas_entrenamiento_semana")),
                    "Plan " + request.plan() + "%");
            if (planChoices.isEmpty()) {
                throw new ResponseStatusException(
                        HttpStatus.BAD_REQUEST,
                        "El plan elegido no está disponible.");
            }
            PlanChoice plan = planChoices.get(0);
            if (schedules.size() > plan.weeklySessions()) {
                throw new ResponseStatusException(
                        HttpStatus.BAD_REQUEST,
                        "El " + plan.name() + " incluye hasta " + plan.weeklySessions()
                                + (plan.weeklySessions() == 1 ? " sesión" : " sesiones") + " por semana.");
            }

            Integer roleId = jdbcTemplate.queryForObject(
                    "SELECT id_rol FROM dbo.Rol WHERE nombre_rol = ?",
                    Integer.class,
                    "Cliente");
            if (roleId == null) {
                throw new IllegalStateException("No se encontró el rol Cliente en dbo.Rol.");
            }

            Integer userId = jdbcTemplate.queryForObject("""
                    INSERT INTO dbo.Usuario
                        (nombres, apellidos, dni, telefono, correo, contrasena, id_rol)
                    OUTPUT INSERTED.id_usuario
                    VALUES (?, ?, ?, ?, ?, ?, ?)
                    """, Integer.class,
                    request.nombres().trim(),
                    request.apellidos().trim(),
                    request.dni().trim(),
                    request.telefono().trim(),
                    request.correo().trim(),
                    passwordEncoder.encode(request.contrasena()),
                    roleId);

            Integer clientId = jdbcTemplate.queryForObject("""
                    INSERT INTO dbo.Cliente (id_usuario, objetivo)
                    OUTPUT INSERTED.id_cliente
                    VALUES (?, ?)
                    """, Integer.class,
                    Objects.requireNonNull(userId),
                    request.objetivo().trim());

            trainingAssignmentService.assignForObjective(
                    Objects.requireNonNull(clientId),
                    request.objetivo());
            String operationCode = cashPayment ? PaymentReferenceGenerator.generate() : approvalCode;
            int paymentId = membershipQueryService.create(
                    new MembershipRequest(clientId, plan.id(), request.metodoPago()),
                    operationCode);
            int reservations = 0;
            Integer membershipId = jdbcTemplate.queryForObject(
                    "SELECT id_membresia FROM dbo.Pago WHERE id_pago = ?",
                    Integer.class,
                    paymentId);
            if (cashPayment) {
                // Efectivo: los horarios esperan al cobro; se reservan cuando recepción confirma el pago.
                membershipQueryService.savePendingSchedules(Objects.requireNonNull(membershipId), schedules);
            } else {
                membershipQueryService.confirmPayment(paymentId);
                // Si un horario ya no tiene cupo, la excepción revierte toda la inscripción.
                for (InscriptionSchedule schedule : schedules) {
                    reservationService.create(new TrainingReservationRequest(
                            Objects.requireNonNull(membershipId),
                            schedule.diaSemana(),
                            schedule.horaInicio()));
                    reservations++;
                }
            }
            return new InscriptionResponse(
                    paymentId,
                    cashPayment ? null : approvalCode,
                    cashPayment ? "Pendiente" : "Pagado",
                    reservations);
        } catch (DataIntegrityViolationException exception) {
            if (!cashPayment && approvalCodeExists(approvalCode)) {
                throw duplicateApprovalCode(exception);
            }
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "El DNI o correo ya está registrado.",
                    exception);
        }
    }

    /** "Plan Básico" → "basico"; mismo formato que envía el formulario. */
    static String planKey(String planName) {
        String plain = Normalizer.normalize(planName, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "")
                .toLowerCase(Locale.ROOT)
                .trim();
        return plain.startsWith("plan ") ? plain.substring(5).trim() : plain;
    }

    private boolean approvalCodeExists(String approvalCode) {
        Integer count = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM dbo.Pago WHERE codigo_operacion = ?",
                Integer.class,
                approvalCode);
        return count != null && count > 0;
    }

    private static ResponseStatusException duplicateApprovalCode() {
        return duplicateApprovalCode(null);
    }

    private static ResponseStatusException duplicateApprovalCode(Throwable cause) {
        return new ResponseStatusException(
                HttpStatus.CONFLICT,
                "Ese código ya está registrado. Ingresa otro código de 6 dígitos.",
                cause);
    }

    private record PlanRow(String name, int weeklySessions, int durationDays) {
    }

    private record PlanChoice(int id, String name, int weeklySessions) {
    }
}
