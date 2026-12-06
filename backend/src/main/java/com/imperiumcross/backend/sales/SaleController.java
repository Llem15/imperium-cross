package com.imperiumcross.backend.sales;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.security.core.annotation.AuthenticationPrincipal;

import com.imperiumcross.backend.security.DatabaseUserPrincipal;

@RestController
@RequestMapping("/api/ventas")
@Validated
public class SaleController {

    private final SaleService saleService;

    public SaleController(SaleService saleService) {
        this.saleService = saleService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public SaleReceipt create(
            @Valid @RequestBody SaleRequest request,
            @AuthenticationPrincipal DatabaseUserPrincipal seller) {
        return saleService.create(request, seller.userId());
    }
}