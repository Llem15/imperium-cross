package com.imperiumcross.backend.portal;

import java.util.List;

import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import com.imperiumcross.backend.security.DatabaseUserPrincipal;

/** Foto de perfil del usuario autenticado, para el menú del panel en cualquier rol. */
@RestController
public class CurrentUserPhotoController {

    private final JdbcTemplate jdbcTemplate;

    public CurrentUserPhotoController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping("/api/auth/me/foto")
    public ResponseEntity<byte[]> photo(@AuthenticationPrincipal DatabaseUserPrincipal user) {
        List<ResponseEntity<byte[]>> rows = jdbcTemplate.query("""
                SELECT foto, tipo_foto FROM dbo.Usuario
                WHERE id_usuario = ? AND foto IS NOT NULL AND tipo_foto IS NOT NULL
                """,
                (rs, rowNum) -> ResponseEntity.ok()
                        .contentType(MediaType.parseMediaType(rs.getString("tipo_foto")))
                        .cacheControl(CacheControl.noCache())
                        .body(rs.getBytes("foto")),
                user.userId());
        // 204: el usuario no tiene foto (no es un error; el panel muestra sus iniciales).
        return rows.isEmpty() ? ResponseEntity.noContent().build() : rows.get(0);
    }
}
