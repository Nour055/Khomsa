package tn.khomsa.api.common;

import java.math.BigDecimal;

public record AdminOrderItemResponse(
        Long productId,
        String productName,
        int quantity,
        BigDecimal unitPrice,
        BigDecimal lineTotal,
        String artisanName,
        String availabilityStatus) {
}
