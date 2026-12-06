package com.imperiumcross.api.clients;

import java.util.List;
import java.util.Map;

import com.imperiumcross.api.scheduling.TrainingAvailableSlot;

/** Lo que el formulario público necesita: horarios con cupo y sesiones semanales de cada plan. */
public record InscriptionOptions(
        List<TrainingAvailableSlot> disponibilidad,
        Map<String, Integer> sesionesPorPlan) {
}
