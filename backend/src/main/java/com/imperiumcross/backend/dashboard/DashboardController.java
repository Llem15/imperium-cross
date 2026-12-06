package com.imperiumcross.backend.dashboard;

import java.time.YearMonth;
import java.time.format.DateTimeParseException;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/resumen")
public class DashboardController {

    private final DashboardQueryService dashboardQueryService;

    public DashboardController(DashboardQueryService dashboardQueryService) {
        this.dashboardQueryService = dashboardQueryService;
    }

    /** {@code ?mes=2026-10} elige el mes del detalle y la actividad; sin él, el mes actual. */
    @GetMapping
    public DashboardSummary summary(@RequestParam(required = false) String mes) {
        YearMonth month;
        try {
            month = mes == null || mes.isBlank() ? YearMonth.now() : YearMonth.parse(mes);
        } catch (DateTimeParseException exception) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "El mes debe tener el formato AAAA-MM.");
        }
        if (month.isAfter(YearMonth.now())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "No se puede consultar un mes futuro.");
        }
        return dashboardQueryService.summary(month);
    }
}
