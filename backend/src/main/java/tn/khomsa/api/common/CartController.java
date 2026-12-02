package tn.khomsa.api.common;

import java.math.BigDecimal;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/cart")
public class CartController {
    private static final String CART_QUERY = """
            SELECT p.*, g.name AS governorate_name, c.name AS category_name, ci.quantity
            FROM cart_items ci
            JOIN products p ON p.id = ci.product_id
            JOIN governorates g ON g.id = p.governorate_id
            JOIN categories c ON c.id = p.category_id
            WHERE ci.user_id = ? AND p.active = TRUE ORDER BY ci.created_at
            """;

    private final JdbcTemplate jdbc;
    private final AuthService authService;
    public CartController(JdbcTemplate jdbc, AuthService authService) { this.jdbc = jdbc; this.authService = authService; }

    @GetMapping
    public CartResponse getCart(@RequestHeader(value = "Authorization", required = false) String token) {
        return cart(authService.requireRole(token, "VISITEUR").id());
    }

    @PostMapping("/items")
    @Transactional
    public CartResponse addItem(@RequestHeader(value = "Authorization", required = false) String token,
            @Valid @RequestBody CartItemRequest request) {
        Long userId = authService.requireRole(token, "VISITEUR").id();
        ensurePurchasable(request.productId(), request.quantity());
        jdbc.update("""
                INSERT INTO cart_items (user_id, product_id, quantity) VALUES (?, ?, ?)
                ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity)
                """, userId, request.productId(), request.quantity());
        ensureCartQuantityWithinStock(userId, request.productId());
        return cart(userId);
    }

    @PatchMapping("/items/{productId}")
    @Transactional
    public CartResponse updateItem(@RequestHeader(value = "Authorization", required = false) String token,
            @PathVariable Long productId, @Valid @RequestBody QuantityRequest request) {
        Long userId = authService.requireRole(token, "VISITEUR").id();
        ensurePurchasable(productId, request.quantity());
        int updated = jdbc.update("UPDATE cart_items SET quantity = ? WHERE user_id = ? AND product_id = ?",
                request.quantity(), userId, productId);
        if (updated == 0) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Article absent du panier");
        return cart(userId);
    }

    @DeleteMapping("/items/{productId}")
    public CartResponse removeItem(@RequestHeader(value = "Authorization", required = false) String token,
            @PathVariable Long productId) {
        Long userId = authService.requireRole(token, "VISITEUR").id();
        jdbc.update("DELETE FROM cart_items WHERE user_id = ? AND product_id = ?", userId, productId);
        return cart(userId);
    }

    @DeleteMapping
    public CartResponse clearCart(@RequestHeader(value = "Authorization", required = false) String token) {
        Long userId = authService.requireRole(token, "VISITEUR").id();
        jdbc.update("DELETE FROM cart_items WHERE user_id = ?", userId);
        return cart(userId);
    }

    private CartResponse cart(Long userId) {
        List<CartItemResponse> items = jdbc.query(CART_QUERY, (rs, rowNum) -> {
            var product = ProductJdbcMapper.from(rs);
            int quantity = rs.getInt("quantity");
            return new CartItemResponse(product, quantity,
                    product.price().multiply(BigDecimal.valueOf(quantity)));
        }, userId);
        BigDecimal total = items.stream().map(CartItemResponse::lineTotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        int count = items.stream().mapToInt(CartItemResponse::quantity).sum();
        return new CartResponse(items, total, count);
    }

    private void ensurePurchasable(Long productId, int quantity) {
        if (quantity < 1) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La quantité doit être positive");
        var rows = jdbc.queryForList("SELECT available, stock FROM products WHERE id = ? AND active = TRUE", productId);
        if (rows.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Produit introuvable");
        var product = rows.get(0);
        if (!Boolean.TRUE.equals(product.get("available")) || quantity > ((Number) product.get("stock")).intValue()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Le stock disponible ne suffit pas");
        }
    }

    private void ensureCartQuantityWithinStock(Long userId, Long productId) {
        var rows = jdbc.queryForList("""
                SELECT ci.quantity, p.stock FROM cart_items ci JOIN products p ON p.id = ci.product_id AND p.active = TRUE
                WHERE ci.user_id = ? AND ci.product_id = ?
                """, userId, productId);
        if (!rows.isEmpty() && ((Number) rows.get(0).get("quantity")).intValue()
                > ((Number) rows.get(0).get("stock")).intValue()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "La quantité totale dépasse le stock disponible");
        }
    }
}
