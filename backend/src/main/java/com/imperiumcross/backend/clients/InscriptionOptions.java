package com.imperiumcross.backend.clients;

import java.util.List;
import java.util.Map;

import com.imperiumcross.backend.scheduling.TrainingAvailableSlot;

/** Lo que el formulario público necesita: horarios con cupo y sesiones semanales de cada plan. */
public record InscriptionOptions(
        List<TrainingAvailableSlot> disponibilidad,
        Map<String, Integer> sesionesPorPlan) {
}
