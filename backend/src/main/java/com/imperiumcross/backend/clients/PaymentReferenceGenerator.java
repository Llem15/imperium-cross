package com.imperiumcross.backend.clients;

import java.util.Locale;
import java.util.UUID;

public final class PaymentReferenceGenerator {

    private PaymentReferenceGenerator() {
    }

    public static String generate() {
        return "IC-" + UUID.randomUUID().toString().replace("-", "").toUpperCase(Locale.ROOT);
    }
}
