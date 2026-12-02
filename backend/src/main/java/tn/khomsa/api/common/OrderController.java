package tn.khomsa.api.common;

import java.math.BigDecimal;
import java.sql.Statement;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import tn.khomsa.api.catalog.ProductResponse;

@RestController
@RequestMapping("/api/orders")
public class OrderController {
    private static final String CART_QUERY = """
            SELECT p.*, g.name AS governorate_name, c.name AS category_name, ci.quantity
            FROM cart_items ci JOIN products p ON p.id = ci.product_id
            JOIN governorates g ON g.id = p.governorate_id
            JOIN categories c ON c.id = p.category_id WHERE ci.user_id = ? AND p.active = TRUE
            """;

    private final JdbcTemplate jdbc;
    private final AuthService authService;
    public OrderController(JdbcTemplate jdbc, AuthService authService) { this.jdbc = jdbc; this.authService = authService; }

    @PostMapping
    @Transactional
    public OrderResponse createOrder(@RequestHeader(value = "Authorization", required = false) String token) {
        Long userId = authService.requireRole(token, "VISITEUR").id();
        List<CartItemResponse> cart = jdbc.query(CART_QUERY, (rs, rowNum) -> {
            ProductResponse product = ProductJdbcMapper.from(rs);
            int quantity = rs.getInt("quantity");
            return new CartItemResponse(product, quantity, product.price().multiply(BigDecimal.valueOf(quantity)));
        }, userId);
        if (cart.isEmpty()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Le panier est vide");

        BigDecimal total = cart.stream().map(CartItemResponse::lineTotal).reduce(BigDecimal.ZERO, BigDecimal::add);
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            var statement = connection.prepareStatement(
                    "INSERT INTO orders (user_id, status, total) VALUES (?, 'en_attente_artisans', ?)",
                    Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, userId);
            statement.setBigDecimal(2, total);
            return statement;
        }, keyHolder);
        long orderId = keyHolder.getKey().longValue();

        for (CartItemResponse line : cart) {
            int changed = jdbc.update("""
                    UPDATE products SET stock = stock - ?
                    WHERE id = ? AND active = TRUE AND available = TRUE AND stock >= ?
                    """, line.quantity(), line.product().id(), line.quantity());
            if (changed == 0) throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Le stock de « " + line.product().name() + " » vient de changer. Actualise ton panier");
            Object artisanId = jdbc.queryForObject(
                    "SELECT artisan_id FROM products WHERE id = ?", Object.class, line.product().id());
            jdbc.update("""
                    INSERT INTO order_items (
                        order_id, product_id, product_name, quantity, unit_price,
                        artisan_id, availability_status
                    ) VALUES (?, ?, ?, ?, ?, ?, ?)
                    """, orderId, line.product().id(), line.product().name(), line.quantity(),
                    line.product().price(), artisanId,
                    artisanId == null ? "disponible" : "a_verifier");
        }
        updateValidationStatus(orderId);
        jdbc.update("DELETE FROM cart_items WHERE user_id = ?", userId);
        return getOrder(userId, orderId);
    }

    @GetMapping
    public List<OrderResponse> getOrders(@RequestHeader(value = "Authorization", required = false) String token) {
        Long userId = authService.requireRole(token, "VISITEUR").id();
        List<Long> orderIds = jdbc.query("SELECT id FROM orders WHERE user_id = ? ORDER BY created_at DESC",
                (rs, rowNum) -> rs.getLong("id"), userId);
        return orderIds.stream().map(id -> getOrder(userId, id)).toList();
    }

    @PostMapping("/{orderId}/received")
    public void confirmReceived(
            @RequestHeader(value = "Authorization", required = false) String token,
            @PathVariable Long orderId) {
        Long userId = authService.requireRole(token, "VISITEUR").id();
        int changed = jdbc.update("""
                UPDATE orders SET status = 'arrivee'
                WHERE id = ? AND user_id = ? AND status = 'en_cours_livraison'
                """, orderId, userId);
        if (changed == 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Seule une commande en livraison peut être confirmée reçue");
        }
    }

    @PostMapping("/{orderId}/cancel")
    @Transactional
    public void cancelOrder(
            @RequestHeader(value = "Authorization", required = false) String token,
            @PathVariable Long orderId) {
        Long userId = authService.requireRole(token, "VISITEUR").id();
        int changed = jdbc.update("""
                UPDATE orders SET status = 'annulee'
                WHERE id = ? AND user_id = ?
                  AND status IN ('en_attente_artisans', 'article_indisponible')
                """, orderId, userId);
        if (changed == 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Cette commande ne peut plus être annulée");
        }
        jdbc.update("""
                UPDATE products p
                JOIN order_items oi ON oi.product_id = p.id
                SET p.stock = p.stock + oi.quantity
                WHERE oi.order_id = ?
                """, orderId);
    }

    private OrderResponse getOrder(Long userId, Long orderId) {
        List<OrderResponse> rows = jdbc.query("""
                SELECT id, status, total, created_at FROM orders WHERE id = ? AND user_id = ?
                """, (rs, rowNum) -> new OrderResponse(rs.getLong("id"), rs.getString("status"),
                rs.getBigDecimal("total"), rs.getTimestamp("created_at").toInstant().toString(),
                jdbc.query("""
                        SELECT product_id, product_name, quantity, unit_price, availability_status
                        FROM order_items WHERE order_id = ? ORDER BY id
                        """, (itemRs, itemRow) -> {
                            BigDecimal lineTotal = itemRs.getBigDecimal("unit_price")
                                    .multiply(BigDecimal.valueOf(itemRs.getInt("quantity")));
                            return new OrderItemResponse(itemRs.getLong("product_id"), itemRs.getString("product_name"),
                                    itemRs.getInt("quantity"), itemRs.getBigDecimal("unit_price"), lineTotal,
                                    itemRs.getString("availability_status"));
                        }, orderId)), orderId, userId);
        if (rows.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Commande introuvable");
        return rows.get(0);
    }

    private void updateValidationStatus(Long orderId) {
        Integer pendingLines = jdbc.queryForObject("""
                SELECT COUNT(*) FROM order_items
                WHERE order_id = ? AND availability_status = 'a_verifier'
                """, Integer.class, orderId);
        if (pendingLines == 0) {
            jdbc.update("UPDATE orders SET status = 'en_cours_livraison' WHERE id = ?", orderId);
        }
    }
}
