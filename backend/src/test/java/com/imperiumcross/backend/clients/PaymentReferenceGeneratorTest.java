package com.imperiumcross.backend.clients;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.HashSet;
import java.util.Set;

import org.junit.jupiter.api.Test;

class PaymentReferenceGeneratorTest {

    @Test
    void generatesUniqueReferencesWithTheDemoPrefix() {
        Set<String> references = new HashSet<>();

        for (int i = 0; i < 1_000; i++) {
            String reference = PaymentReferenceGenerator.generate();
            assertTrue(reference.matches("IC-[A-F0-9]{32}"));
            references.add(reference);
        }

        assertEquals(1_000, references.size());
    }
}
