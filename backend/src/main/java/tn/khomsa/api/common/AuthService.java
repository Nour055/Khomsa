package tn.khomsa.api.common;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.HexFormat;
import java.util.Map;
import java.util.UUID;
import java.util.Locale;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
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
        try {
            jdbc.update("INSERT INTO users (email, password_hash, full_name, phone) VALUES (?, ?, ?, ?)",
                    email, passwordEncoder.encode(request.password()), request.fullName().trim(), clean(request.phone()));
        } catch (DuplicateKeyException exception) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Cette adresse e-mail possède déjà un compte");
        }
        return createSession(findByEmail(email));
    }

    public AuthSessionResponse login(LoginRequest request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        var rows = jdbc.queryForList("SELECT id, email, full_name, phone, password_hash FROM users WHERE email = ?", email);
        if (rows.isEmpty()) throw invalidCredentials();
        Map<String, Object> row = rows.get(0);
        if (!passwordEncoder.matches(request.password(), (String) row.get("password_hash"))) throw invalidCredentials();
        return createSession(profile(row));
    }

    public UserProfile requireUser(String authorization) {
        if (authorization == null || !authorization.startsWith("Bearer ")) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Connecte-toi pour accéder à cette fonctionnalité");
        }
        String token = authorization.substring(7).trim();
        var rows = jdbc.queryForList("""
                SELECT user_id FROM auth_sessions
                WHERE token_hash = ? AND expires_at > CURRENT_TIMESTAMP
                """, hash(token));
        if (rows.isEmpty()) throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "La session a expiré. Connecte-toi à nouveau");
        Long userId = ((Number) rows.get(0).get("user_id")).longValue();
        return findById(userId);
    }

    public UserProfile updateProfile(Long userId, ProfileUpdateRequest request) {
        jdbc.update("UPDATE users SET full_name = ?, phone = ? WHERE id = ?",
                request.fullName().trim(), clean(request.phone()), userId);
        return findById(userId);
    }

    public void logout(String authorization) {
        if (authorization != null && authorization.startsWith("Bearer ")) {
            jdbc.update("DELETE FROM auth_sessions WHERE token_hash = ?", hash(authorization.substring(7).trim()));
        }
    }

    private AuthSessionResponse createSession(UserProfile user) {
        String token = UUID.randomUUID().toString();
        jdbc.update("INSERT INTO auth_sessions (token_hash, user_id, expires_at) VALUES (?, ?, ?)",
                hash(token), user.id(), Timestamp.from(Instant.now().plus(30, ChronoUnit.DAYS)));
        return new AuthSessionResponse(token, user);
    }

    private UserProfile findByEmail(String email) {
        return jdbc.queryForObject("SELECT id, email, full_name, phone FROM users WHERE email = ?",
                (rs, rowNum) -> new UserProfile(rs.getLong("id"), rs.getString("email"), rs.getString("full_name"), rs.getString("phone")), email);
    }

    private UserProfile findById(Long id) {
        return jdbc.query("SELECT id, email, full_name, phone FROM users WHERE id = ?",
                        (rs, rowNum) -> new UserProfile(rs.getLong("id"), rs.getString("email"), rs.getString("full_name"), rs.getString("phone")), id)
                .stream().findFirst().orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Compte introuvable"));
    }

    private UserProfile profile(Map<String, Object> row) {
        return new UserProfile(((Number) row.get("id")).longValue(), (String) row.get("email"),
                (String) row.get("full_name"), (String) row.get("phone"));
    }

    private ResponseStatusException invalidCredentials() {
        return new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Adresse e-mail ou mot de passe incorrect");
    }

    private String clean(String value) { return value == null || value.isBlank() ? null : value.trim(); }

    private String hash(String token) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(token.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException exception) {
            throw new IllegalStateException("SHA-256 indisponible", exception);
        }
    }
}
