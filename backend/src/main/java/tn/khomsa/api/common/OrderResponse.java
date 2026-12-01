package tn.khomsa.api.common;

import java.math.BigDecimal;
import java.util.List;

public record OrderResponse(Long id, String status, BigDecimal total,
        String createdAt, List<OrderItemResponse> items) {
}
