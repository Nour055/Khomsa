package tn.khomsa.api.common;

import java.math.BigDecimal;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/admin")
public class AdminController {
    private final JdbcTemplate jdbc;
    private final AuthService authService;

    public AdminController(JdbcTemplate jdbc, AuthService authService) {
        this.jdbc = jdbc;
        this.authService = authService;
    }

    @GetMapping("/dashboard")
    public AdminDashboardResponse dashboard(
            @RequestHeader(value = "Authorization", required = false) String token) {
        requireAdmin(token);
        return new AdminDashboardResponse(statistics(), users(), orders());
    }

    @PostMapping("/orders/{orderId}/approve")
    public void approveOrder(
            @RequestHeader(value = "Authorization", required = false) String token,
            @PathVariable Long orderId) {
        requireAdmin(token);
        changeOrderStatus(orderId, "a_valider_admin", "en_cours_livraison",
                "La commande doit d’abord être validée disponible par tous les artisans");
    }

    @PostMapping("/orders/{orderId}/arrived")
    public void markArrived(
            @RequestHeader(value = "Authorization", required = false) String token,
            @PathVariable Long orderId) {
        requireAdmin(token);
        changeOrderStatus(orderId, "en_cours_livraison", "arrivee",
                "Seule une commande en cours de livraison peut être marquée comme arrivée");
    }

    @PostMapping("/orders/{orderId}/cancel")
    @Transactional
    public void cancelOrder(
            @RequestHeader(value = "Authorization", required = false) String token,
            @PathVariable Long orderId) {
        requireAdmin(token);
        int changed = jdbc.update("""
                UPDATE orders SET status = 'annulee'
                WHERE id = ? AND status IN (
                    'en_attente_artisans', 'a_valider_admin', 'article_indisponible'
                )
                """, orderId);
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

    private AdminStatisticsResponse statistics() {
        int totalUsers = count("SELECT COUNT(*) FROM users");
        int visitors = count("SELECT COUNT(*) FROM users WHERE role = 'VISITEUR'");
        int artisans = count("SELECT COUNT(*) FROM users WHERE role = 'ARTISAN'");
        int totalProducts = count("SELECT COUNT(*) FROM products");
        int waitingForArtisans = count("SELECT COUNT(*) FROM orders WHERE status = 'en_attente_artisans'");
        int waitingForAdmin = count("SELECT COUNT(*) FROM orders WHERE status = 'a_valider_admin'");
        int inDelivery = count("SELECT COUNT(*) FROM orders WHERE status = 'en_cours_livraison'");
        int arrived = count("SELECT COUNT(*) FROM orders WHERE status = 'arrivee'");
        return new AdminStatisticsResponse(totalUsers, visitors, artisans, totalProducts,
                waitingForArtisans, waitingForAdmin, inDelivery, arrived);
    }

    private List<AdminUserResponse> users() {
        return jdbc.query("""
                SELECT id, full_name, email, phone, role, created_at
                FROM users ORDER BY created_at DESC
                """, (rs, rowNum) -> new AdminUserResponse(
                rs.getLong("id"), rs.getString("full_name"), rs.getString("email"),
                rs.getString("phone"), rs.getString("role"),
                rs.getTimestamp("created_at").toInstant().toString()));
    }

    private List<AdminOrderResponse> orders() {
        return jdbc.query("""
                SELECT o.id, o.status, o.total, o.created_at,
                       u.full_name AS customer_name, u.email AS customer_email
                FROM orders o JOIN users u ON u.id = o.user_id
                ORDER BY o.created_at DESC
                """, (rs, rowNum) -> {
            long orderId = rs.getLong("id");
            return new AdminOrderResponse(orderId, rs.getString("customer_name"),
                    rs.getString("customer_email"), rs.getString("status"),
                    rs.getBigDecimal("total"), rs.getTimestamp("created_at").toInstant().toString(),
                    orderItems(orderId));
        });
    }

    private List<AdminOrderItemResponse> orderItems(Long orderId) {
        return jdbc.query("""
                SELECT oi.product_id, oi.product_name, oi.quantity, oi.unit_price,
                       oi.availability_status, a.name AS artisan_name
                FROM order_items oi
                LEFT JOIN artisans a ON a.id = oi.artisan_id
                WHERE oi.order_id = ? ORDER BY oi.id
                """, (rs, rowNum) -> {
            int quantity = rs.getInt("quantity");
            BigDecimal unitPrice = rs.getBigDecimal("unit_price");
            return new AdminOrderItemResponse(rs.getLong("product_id"), rs.getString("product_name"),
                    quantity, unitPrice, unitPrice.multiply(BigDecimal.valueOf(quantity)),
                    rs.getString("artisan_name"), rs.getString("availability_status"));
        }, orderId);
    }

    private int count(String sql) {
        Integer value = jdbc.queryForObject(sql, Integer.class);
        return value == null ? 0 : value;
    }

    private void changeOrderStatus(Long orderId, String current, String next, String message) {
        int changed = jdbc.update("UPDATE orders SET status = ? WHERE id = ? AND status = ?",
                next, orderId, current);
        if (changed == 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, message);
        }
    }

    private UserProfile requireAdmin(String token) {
        return authService.requireRole(token, "ADMIN");
    }
}
