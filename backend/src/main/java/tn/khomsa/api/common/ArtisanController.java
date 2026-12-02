package tn.khomsa.api.common;

import java.sql.Statement;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.dao.DuplicateKeyException;
import jakarta.validation.Valid;
import tn.khomsa.api.catalog.CategoryResponse;
import tn.khomsa.api.catalog.ProductResponse;

@RestController
@RequestMapping("/api/artisan")
public class ArtisanController {
    private final JdbcTemplate jdbc;
    private final AuthService authService;

    public ArtisanController(JdbcTemplate jdbc, AuthService authService) {
        this.jdbc = jdbc;
        this.authService = authService;
    }

    @PostMapping("/categories")
    public CategoryResponse addCategory(
            @RequestHeader(value = "Authorization", required = false) String token,
            @Valid @RequestBody ArtisanCategoryRequest request) {
        artisanId(token);
        String name = request.name().trim();
        try {
            KeyHolder keyHolder = new GeneratedKeyHolder();
            jdbc.update(connection -> {
                var statement = connection.prepareStatement(
                        "INSERT INTO categories (name) VALUES (?)", Statement.RETURN_GENERATED_KEYS);
                statement.setString(1, name);
                return statement;
            }, keyHolder);
            return new CategoryResponse(keyHolder.getKey().longValue(), name);
        } catch (DuplicateKeyException exception) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Cette catégorie existe déjà. Choisis-la dans la liste.");
        }
    }

    @GetMapping("/products")
    public List<ProductResponse> myProducts(
            @RequestHeader(value = "Authorization", required = false) String token) {
        Long artisanId = artisanId(token);
        return jdbc.query("""
                SELECT p.*, g.name AS governorate_name, c.name AS category_name
                FROM products p
                JOIN governorates g ON g.id = p.governorate_id
                JOIN categories c ON c.id = p.category_id
                WHERE p.artisan_id = ? ORDER BY p.created_at DESC
                """, (rs, rowNum) -> ProductJdbcMapper.from(rs), artisanId);
    }

    @PostMapping("/products")
    @Transactional
    public ProductResponse addProduct(
            @RequestHeader(value = "Authorization", required = false) String token,
            @Valid @RequestBody ArtisanProductRequest request) {
        Long artisanId = artisanId(token);
        if (!exists("SELECT COUNT(*) FROM governorates WHERE id = ?", request.governorateId())) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Gouvernorat introuvable");
        }
        if (!exists("SELECT COUNT(*) FROM categories WHERE id = ?", request.categoryId())) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Catégorie introuvable");
        }

        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            var statement = connection.prepareStatement("""
                    INSERT INTO products (
                        name, description, price, image_url, image_credit,
                        cultural_story, cultural_source_url, is_demo, available,
                        stock, popularity_score, governorate_id, category_id, artisan_id
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, FALSE, ?, ?, 0, ?, ?, ?)
                    """, Statement.RETURN_GENERATED_KEYS);
            statement.setString(1, request.name().trim());
            statement.setString(2, request.description().trim());
            statement.setBigDecimal(3, request.price());
            statement.setString(4, clean(request.imageUrl()));
            statement.setString(5, clean(request.imageCredit()));
            statement.setString(6, clean(request.culturalStory()));
            statement.setString(7, clean(request.culturalSourceUrl()));
            statement.setBoolean(8, request.available());
            statement.setInt(9, request.stock());
            statement.setLong(10, request.governorateId());
            statement.setLong(11, request.categoryId());
            statement.setLong(12, artisanId);
            return statement;
        }, keyHolder);
        return product(keyHolder.getKey().longValue());
    }

    @GetMapping("/orders")
    public List<ArtisanOrderLineResponse> myOrderLines(
            @RequestHeader(value = "Authorization", required = false) String token) {
        Long artisanId = artisanId(token);
        return jdbc.query("""
                SELECT o.id AS order_id, o.status, o.created_at,
                       u.full_name AS customer_name, u.email AS customer_email,
                       oi.product_id, oi.product_name, oi.quantity, oi.unit_price,
                       oi.availability_status
                FROM order_items oi
                JOIN orders o ON o.id = oi.order_id
                JOIN users u ON u.id = o.user_id
                JOIN products p ON p.id = oi.product_id
                WHERE p.artisan_id = ?
                ORDER BY o.created_at DESC, oi.id
                """, (rs, rowNum) -> {
            var unitPrice = rs.getBigDecimal("unit_price");
            int quantity = rs.getInt("quantity");
            return new ArtisanOrderLineResponse(
                    rs.getLong("order_id"), rs.getString("status"),
                    rs.getTimestamp("created_at").toInstant().toString(),
                    rs.getString("customer_name"), rs.getString("customer_email"),
                    rs.getLong("product_id"), rs.getString("product_name"), quantity,
                    unitPrice, unitPrice.multiply(java.math.BigDecimal.valueOf(quantity)),
                    rs.getString("availability_status"));
        }, artisanId);
    }

    @PatchMapping("/orders/{orderId}/products/{productId}/availability")
    @Transactional
    public void confirmAvailability(
            @RequestHeader(value = "Authorization", required = false) String token,
            @PathVariable Long orderId,
            @PathVariable Long productId,
            @Valid @RequestBody ArtisanAvailabilityRequest request) {
        Long artisanId = artisanId(token);
        String availability = request.available() ? "disponible" : "indisponible";
        int updated = jdbc.update("""
                UPDATE order_items oi
                JOIN orders o ON o.id = oi.order_id
                SET oi.availability_status = ?
                WHERE oi.order_id = ? AND oi.product_id = ? AND oi.artisan_id = ?
                  AND o.status = 'en_attente_artisans'
                """, availability, orderId, productId, artisanId);
        if (updated == 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Cette ligne n’est pas à valider par ton atelier");
        }
        updateOrderStatus(orderId);
    }

    private void updateOrderStatus(Long orderId) {
        Integer pending = jdbc.queryForObject("""
                SELECT COUNT(*) FROM order_items
                WHERE order_id = ? AND availability_status = 'a_verifier'
                """, Integer.class, orderId);
        if (pending != 0) return;

        Integer unavailable = jdbc.queryForObject("""
                SELECT COUNT(*) FROM order_items
                WHERE order_id = ? AND availability_status = 'indisponible'
                """, Integer.class, orderId);
        jdbc.update("UPDATE orders SET status = ? WHERE id = ? AND status = 'en_attente_artisans'",
                unavailable > 0 ? "article_indisponible" : "en_cours_livraison", orderId);
    }

    private Long artisanId(String token) {
        UserProfile user = authService.requireRole(token, "ARTISAN");
        if (user.artisanId() == null) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Aucun profil artisan n’est lié à ce compte");
        }
        return user.artisanId();
    }

    private boolean exists(String sql, Long id) {
        return jdbc.queryForObject(sql, Integer.class, id) > 0;
    }

    private ProductResponse product(Long id) {
        return jdbc.query("""
                SELECT p.*, g.name AS governorate_name, c.name AS category_name
                FROM products p
                JOIN governorates g ON g.id = p.governorate_id
                JOIN categories c ON c.id = p.category_id
                WHERE p.id = ?
                """, (rs, rowNum) -> ProductJdbcMapper.from(rs), id).stream().findFirst()
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Article introuvable"));
    }

    private String clean(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
