package tn.khomsa.api.common;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.HexFormat;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class AuthService {
    private final JdbcTemplate jdbc;
    private final PasswordEncoder passwordEncoder;

    public AuthService(JdbcTemplate jdbc, PasswordEncoder passwordEncoder) {
        this.jdbc = jdbc;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public AuthSessionResponse register(RegisterRequest request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        String role = request.role() == null ? "VISITEUR" : request.role();
        if (!role.equals("VISITEUR") && !role.equals("ARTISAN")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "Choisis un rôle visiteur ou artisan");
        }
        Long artisanId = role.equals("ARTISAN") ? createArtisan(request, email) : null;
        try {
            jdbc.update("""
                    INSERT INTO users (email, password_hash, full_name, phone, role, artisan_id)
                    VALUES (?, ?, ?, ?, ?, ?)
                    """, email, passwordEncoder.encode(request.password()), request.fullName().trim(),
                    clean(request.phone()), role, artisanId);
        } catch (DuplicateKeyException exception) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Cette adresse e-mail possède déjà un compte");
        }
        return createSession(findByEmail(email));
    }

    public AuthSessionResponse login(LoginRequest request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        var rows = jdbc.queryForList("""
                SELECT id, email, full_name, phone, role, artisan_id, password_hash
                FROM users WHERE email = ?
                """, email);
        if (rows.isEmpty()) throw invalidCredentials();
        Map<String, Object> row = rows.get(0);
        if (!passwordEncoder.matches(request.password(), (String) row.get("password_hash"))) {
            throw invalidCredentials();
        }
        return createSession(profile(row));
    }

    public UserProfile requireUser(String authorization) {
        if (authorization == null || !authorization.startsWith("Bearer ")) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED,
                    "Connecte-toi pour accéder à cette fonctionnalité");
        }
        String token = authorization.substring(7).trim();
        var rows = jdbc.queryForList("""
                SELECT user_id FROM auth_sessions
                WHERE token_hash = ? AND expires_at > CURRENT_TIMESTAMP
                """, hash(token));
        if (rows.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED,
                    "La session a expiré. Connecte-toi à nouveau");
        }
        Long userId = ((Number) rows.get(0).get("user_id")).longValue();
        return findById(userId);
    }

    public UserProfile requireRole(String authorization, String expectedRole) {
        UserProfile user = requireUser(authorization);
        if (!expectedRole.equals(user.role())) {
            String message = switch (expectedRole) {
                case "ARTISAN" -> "Cette fonction est réservée aux artisans";
                default -> "Cette fonction est réservée aux visiteurs";
            };
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, message);
        }
        return user;
    }

    public UserProfile updateProfile(Long userId, ProfileUpdateRequest request) {
        jdbc.update("UPDATE users SET full_name = ?, phone = ? WHERE id = ?",
                request.fullName().trim(), clean(request.phone()), userId);
        return findById(userId);
    }

    public void logout(String authorization) {
        if (authorization != null && authorization.startsWith("Bearer ")) {
            jdbc.update("DELETE FROM auth_sessions WHERE token_hash = ?",
                    hash(authorization.substring(7).trim()));
        }
    }

    private Long createArtisan(RegisterRequest request, String email) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            var statement = connection.prepareStatement("""
                    INSERT INTO artisans (name, location, contact_email) VALUES (?, ?, ?)
                    """, Statement.RETURN_GENERATED_KEYS);
            statement.setString(1, request.fullName().trim());
            statement.setString(2, clean(request.artisanLocation()));
            statement.setString(3, email);
            return statement;
        }, keyHolder);
        return keyHolder.getKey().longValue();
    }

    private AuthSessionResponse createSession(UserProfile user) {
        String token = UUID.randomUUID().toString();
        jdbc.update("INSERT INTO auth_sessions (token_hash, user_id, expires_at) VALUES (?, ?, ?)",
                hash(token), user.id(), Timestamp.from(Instant.now().plus(30, ChronoUnit.DAYS)));
        return new AuthSessionResponse(token, user);
    }

    private UserProfile findByEmail(String email) {
        return jdbc.queryForObject("""
                SELECT id, email, full_name, phone, role, artisan_id
                FROM users WHERE email = ?
                """, (rs, rowNum) -> profile(rs.getLong("id"), rs.getString("email"),
                rs.getString("full_name"), rs.getString("phone"), rs.getString("role"),
                (Long) rs.getObject("artisan_id")), email);
    }

    private UserProfile findById(Long id) {
        return jdbc.query("""
                        SELECT id, email, full_name, phone, role, artisan_id
                        FROM users WHERE id = ?
                        """, (rs, rowNum) -> profile(rs.getLong("id"), rs.getString("email"),
                        rs.getString("full_name"), rs.getString("phone"), rs.getString("role"),
                        (Long) rs.getObject("artisan_id")), id)
                .stream().findFirst().orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.UNAUTHORIZED, "Compte introuvable"));
    }

    private UserProfile profile(Map<String, Object> row) {
        Object artisanId = row.get("artisan_id");
        return profile(((Number) row.get("id")).longValue(), (String) row.get("email"),
                (String) row.get("full_name"), (String) row.get("phone"), (String) row.get("role"),
                artisanId == null ? null : ((Number) artisanId).longValue());
    }

    private UserProfile profile(Long id, String email, String name, String phone, String role, Long artisanId) {
        return new UserProfile(id, email, name, phone, role, artisanId);
    }

    private ResponseStatusException invalidCredentials() {
        return new ResponseStatusException(HttpStatus.UNAUTHORIZED,
                "Adresse e-mail ou mot de passe incorrect");
    }

    private String clean(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }

    private String hash(String token) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256")
                    .digest(token.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException exception) {
            throw new IllegalStateException("SHA-256 indisponible", exception);
        }
    }
}
