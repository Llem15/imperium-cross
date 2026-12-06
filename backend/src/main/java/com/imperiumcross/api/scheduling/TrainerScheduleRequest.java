package com.imperiumcross.api.scheduling;

import java.util.List;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;

public record TrainerScheduleRequest(
        @NotNull List<@Valid TrainerShiftRequest> horarios) {
}
