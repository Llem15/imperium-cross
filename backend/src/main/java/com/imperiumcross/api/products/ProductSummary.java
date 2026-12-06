package com.imperiumcross.api.products;

import java.math.BigDecimal;

public record ProductSummary(
        int idProducto,
        String nombreProducto,
        String descripcionProducto,
        BigDecimal precio,
        String categoria,
        int stock,
        int stockMinimo,
        boolean activo,
        boolean tieneImagen) {
}
