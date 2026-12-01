package tn.khomsa.api.common;

import java.math.BigDecimal;
import java.util.List;

public record AdminOrderResponse(
        Long id,
        String customerName,
        String customerEmail,
        String status,
        BigDecimal total,
        String createdAt,
        List<AdminOrderItemResponse> items) {
}
