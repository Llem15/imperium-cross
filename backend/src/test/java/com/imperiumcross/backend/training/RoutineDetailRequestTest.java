package com.imperiumcross.backend.training;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

class RoutineDetailRequestTest {

    @Test
    void acceptsRepetitionsIntervalsAndTimeOnly() {
        assertTrue(new RoutineDetailRequest(1, 3, 12, null, 60).isPrescriptionValid());
        assertTrue(new RoutineDetailRequest(12, 3, null, 60, 75).isPrescriptionValid());
        assertTrue(new RoutineDetailRequest(4, null, null, 45, 60).isPrescriptionValid());
    }

    @Test
    void rejectsIncompleteOrMixedPrescriptions() {
        assertFalse(new RoutineDetailRequest(1, 3, 12, 60, 60).isPrescriptionValid());
        assertFalse(new RoutineDetailRequest(1, null, 12, null, 60).isPrescriptionValid());
        assertFalse(new RoutineDetailRequest(1, 3, null, null, 60).isPrescriptionValid());
        assertFalse(new RoutineDetailRequest(1, null, null, 45, null).isPrescriptionValid());
    }
}
