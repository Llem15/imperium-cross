package com.imperiumcross.backend.security.recovery;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

class PasswordRecoveryTokensTest {

    @Test
    void tokensAreRandomAndUrlSafe() {
        String first = PasswordRecoveryService.newToken();
        String second = PasswordRecoveryService.newToken();
        assertEquals(43, first.length());
        assertTrue(first.matches("[A-Za-z0-9_-]+"));
        assertNotEquals(first, second);
    }

    @Test
    void onlyTheSha256HashIsStored() {
        String hash = PasswordRecoveryService.hash("abc");
        assertEquals(64, hash.length());
        assertEquals("ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad", hash);
    }

    @Test
    void theEmailEscapesTheNameAndIncludesTheLink() {
        String html = PasswordResetMailer.html("<Ana>", "http://localhost:3000/restablecer?token=x&y", 30);
        assertTrue(html.contains("&lt;Ana&gt;"));
        assertFalse(html.contains("<Ana>"));
        assertTrue(html.contains("token=x&amp;y"));
        assertTrue(PasswordResetMailer.plainText("Ana", "http://enlace", 30).contains("30 minutos"));
    }
}
