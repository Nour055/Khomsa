package tn.khomsa.api.common;

import java.math.BigDecimal;

public record ArtisanOrderLineResponse(
        Long orderId,
        String status,
        String createdAt,
        String customerName,
        String customerEmail,
        Long productId,
        String productName,
        int quantity,
        BigDecimal unitPrice,
        BigDecimal lineTotal,
        String availabilityStatus) {
}
