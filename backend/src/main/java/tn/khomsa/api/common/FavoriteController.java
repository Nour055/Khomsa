package tn.khomsa.api.common;

import java.util.List;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import tn.khomsa.api.catalog.ProductResponse;

@RestController
@RequestMapping("/api/favorites")
public class FavoriteController {
    private final JdbcTemplate jdbc;
    private final AuthService authService;
    public FavoriteController(JdbcTemplate jdbc, AuthService authService) { this.jdbc = jdbc; this.authService = authService; }

    @GetMapping
    public List<ProductResponse> getFavorites(@RequestHeader(value = "Authorization", required = false) String token) {
        Long userId = authService.requireRole(token, "VISITEUR").id();
        return jdbc.query("""
                SELECT p.*, g.name AS governorate_name, c.name AS category_name
                FROM favorites f JOIN products p ON p.id = f.product_id
                JOIN governorates g ON g.id = p.governorate_id
                JOIN categories c ON c.id = p.category_id
                WHERE f.user_id = ? AND p.active = TRUE ORDER BY f.created_at DESC
                """, (rs, rowNum) -> ProductJdbcMapper.from(rs), userId);
    }

    @PostMapping
    public List<ProductResponse> addFavorite(@RequestHeader(value = "Authorization", required = false) String token,
            @Valid @RequestBody ProductIdRequest request) {
        Long userId = authService.requireRole(token, "VISITEUR").id();
        Integer exists = jdbc.query("SELECT id FROM products WHERE id = ? AND active = TRUE", rs -> rs.next() ? rs.getInt(1) : null, request.productId());
        if (exists == null) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Produit introuvable");
        jdbc.update("INSERT IGNORE INTO favorites (user_id, product_id) VALUES (?, ?)", userId, request.productId());
        return getFavorites(token);
    }

    @DeleteMapping("/{productId}")
    public List<ProductResponse> removeFavorite(@RequestHeader(value = "Authorization", required = false) String token,
            @PathVariable Long productId) {
        Long userId = authService.requireRole(token, "VISITEUR").id();
        jdbc.update("DELETE FROM favorites WHERE user_id = ? AND product_id = ?", userId, productId);
        return getFavorites(token);
    }
}
