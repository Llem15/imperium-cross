package com.imperiumcross.backend.security;

import jakarta.servlet.DispatcherType;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.AuthenticationProvider;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
public class SecurityConfiguration {

    @Bean
    PasswordEncoder passwordEncoder() {
        return new LegacyAwareBcryptPasswordEncoder();
    }

    @Bean
    AuthenticationProvider databaseAuthenticationProvider(
            DatabaseUserDetailsService userDetailsService,
            DatabaseUserDetailsPasswordService passwordService,
            PasswordEncoder passwordEncoder) {
        DaoAuthenticationProvider provider = new DaoAuthenticationProvider(userDetailsService);
        provider.setPasswordEncoder(passwordEncoder);
        provider.setUserDetailsPasswordService(passwordService);
        return provider;
    }

    @Bean
    SecurityFilterChain apiSecurityFilterChain(
            HttpSecurity http,
            AuthenticationProvider databaseAuthenticationProvider) throws Exception {
        http
                .cors(Customizer.withDefaults())
                .csrf(AbstractHttpConfigurer::disable)
                .sessionManagement(session -> session
                        .sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .requestCache(AbstractHttpConfigurer::disable)
                .formLogin(AbstractHttpConfigurer::disable)
                .logout(AbstractHttpConfigurer::disable)
                .authenticationProvider(databaseAuthenticationProvider)
                .authorizeHttpRequests(authorize -> authorize
                        // Los reenvíos internos a /error deben conservar su estado real (400, 409,
                        // 500...). Sin esto, denyAll() los convierte en 401 y oculta la causa.
                        .dispatcherTypeMatchers(DispatcherType.ERROR).permitAll()
                        .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                        .requestMatchers(HttpMethod.GET, "/actuator/health").permitAll()
                        .requestMatchers(HttpMethod.GET, "/api/auth/me", "/api/auth/me/foto").authenticated()
                        .requestMatchers("/api/socio/**").hasRole("MEMBER")
                        .requestMatchers("/api/entrenador/**").hasRole("TRAINER")
                        .requestMatchers(HttpMethod.POST, "/api/ventas").hasAnyRole("ADMIN", "RECEPTION")
                        .requestMatchers(HttpMethod.GET, "/api/productos/*/imagen", "/api/ejercicios/*/imagen")
                        .hasAnyRole("ADMIN", "RECEPTION", "TRAINER", "MEMBER")
                        .requestMatchers(HttpMethod.POST, "/api/ejercicios").hasAnyRole("ADMIN", "TRAINER")
                        .requestMatchers(HttpMethod.GET, "/api/resumen").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.POST, "/api/inscripciones").permitAll()
                        .requestMatchers(HttpMethod.GET, "/api/inscripciones/opciones").permitAll()
                        .requestMatchers(HttpMethod.POST, "/api/auth/recuperacion/solicitar", "/api/auth/recuperacion/restablecer").permitAll()
                        .requestMatchers(HttpMethod.GET, "/api/ejercicios")
                        .hasAnyRole("ADMIN", "RECEPTION", "TRAINER", "MEMBER")
                        .requestMatchers(HttpMethod.GET, "/api/planes", "/api/productos")
                        .hasAnyRole("ADMIN", "RECEPTION", "TRAINER", "MEMBER")
                        .requestMatchers(HttpMethod.POST, "/api/planes", "/api/productos")
                        .hasRole("ADMIN")
                        .requestMatchers(HttpMethod.PUT, "/api/planes/**", "/api/productos/**")
                        .hasRole("ADMIN")
                        .requestMatchers(HttpMethod.DELETE, "/api/productos/**")
                        .hasRole("ADMIN")
                        .requestMatchers(HttpMethod.DELETE, "/api/clientes/**")
                        .hasRole("ADMIN")
                        .requestMatchers("/api/clientes", "/api/clientes/**")
                        .hasAnyRole("ADMIN", "RECEPTION")
                        .requestMatchers("/api/membresias", "/api/membresias/**", "/api/pagos/**")
                        .hasAnyRole("ADMIN", "RECEPTION")
                        .requestMatchers("/api/asistencias", "/api/asistencias/**")
                        .hasAnyRole("ADMIN", "RECEPTION")
                        .requestMatchers("/api/usuarios", "/api/usuarios/**")
                        .hasRole("ADMIN")
                        .requestMatchers(HttpMethod.GET, "/api/rutinas")
                        .hasAnyRole("ADMIN", "TRAINER")
                        .requestMatchers("/api/rutinas", "/api/rutinas/**")
                        .hasAnyRole("ADMIN", "TRAINER")
                        .requestMatchers("/api/horarios/entrenadores", "/api/horarios/entrenadores/**")
                        .hasRole("ADMIN")
                        .requestMatchers("/api/reservas", "/api/reservas/**")
                        .hasRole("ADMIN")
                        .requestMatchers("/api/nutricion/**").hasRole("MEMBER")
                        .anyRequest().denyAll())
                .httpBasic(basic -> basic.realmName("Imperium Cross API"));

        return http.build();
    }
}
