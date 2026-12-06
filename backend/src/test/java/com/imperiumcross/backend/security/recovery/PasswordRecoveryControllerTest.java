package com.imperiumcross.backend.security.recovery;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpStatus;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.web.server.ResponseStatusException;

import com.imperiumcross.backend.security.DatabaseUserDetailsPasswordService;
import com.imperiumcross.backend.security.DatabaseUserDetailsService;
import com.imperiumcross.backend.security.SecurityConfiguration;

/** Los endpoints de recuperación son públicos, validan la entrada y no revelan si el correo existe. */
@WebMvcTest(controllers = PasswordRecoveryController.class)
@Import({SecurityConfiguration.class, PasswordRecoveryControllerTest.TestBeans.class})
class PasswordRecoveryControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private PasswordRecoveryService recoveryService;

    @BeforeEach
    void reset() {
        Mockito.reset(recoveryService);
    }

    @Test
    void requestingALinkIsPublicAndAlwaysAnswersTheSame() throws Exception {
        mockMvc.perform(post("/api/auth/recuperacion/solicitar")
                        .contentType("application/json")
                        .content("{\"correo\":\"nadie.registrado@gmail.com\"}"))
                .andExpect(status().isAccepted())
                .andExpect(jsonPath("$.mensaje").value(PasswordRecoveryController.SENT_MESSAGE));
        Mockito.verify(recoveryService).requestReset("nadie.registrado@gmail.com");
    }

    @Test
    void rejectsAnInvalidEmailOrAWeakPassword() throws Exception {
        mockMvc.perform(post("/api/auth/recuperacion/solicitar")
                        .contentType("application/json")
                        .content("{\"correo\":\"no-es-correo\"}"))
                .andExpect(status().isBadRequest());
        mockMvc.perform(post("/api/auth/recuperacion/restablecer")
                        .contentType("application/json")
                        .content("{\"token\":\"abc\",\"contrasena\":\"solo-letras\"}"))
                .andExpect(status().isBadRequest());
        Mockito.verifyNoInteractions(recoveryService);
    }

    @Test
    void resetsThePasswordOrExplainsThatTheLinkExpired() throws Exception {
        mockMvc.perform(post("/api/auth/recuperacion/restablecer")
                        .contentType("application/json")
                        .content("{\"token\":\"vigente\",\"contrasena\":\"NuevaClave2026\"}"))
                .andExpect(status().isOk());
        Mockito.verify(recoveryService).resetPassword("vigente", "NuevaClave2026");

        Mockito.doThrow(new ResponseStatusException(HttpStatus.BAD_REQUEST, PasswordRecoveryService.INVALID_LINK))
                .when(recoveryService).resetPassword("vencido", "NuevaClave2026");
        mockMvc.perform(post("/api/auth/recuperacion/restablecer")
                        .contentType("application/json")
                        .content("{\"token\":\"vencido\",\"contrasena\":\"NuevaClave2026\"}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.detail").value(PasswordRecoveryService.INVALID_LINK));
    }

    @TestConfiguration
    @EnableWebSecurity
    static class TestBeans {

        @Bean
        DatabaseUserDetailsService databaseUserDetailsService() {
            return new DatabaseUserDetailsService(null) {
                @Override
                public org.springframework.security.core.userdetails.UserDetails loadUserByUsername(String email) {
                    throw new UsernameNotFoundException("Sin usuarios en esta prueba.");
                }
            };
        }

        @Bean
        DatabaseUserDetailsPasswordService databaseUserDetailsPasswordService() {
            return new DatabaseUserDetailsPasswordService(null);
        }

        @Bean
        PasswordRecoveryService passwordRecoveryService() {
            return Mockito.mock(PasswordRecoveryService.class);
        }
    }
}
