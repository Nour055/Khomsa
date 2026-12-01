package tn.khomsa.api.common;

import java.math.BigDecimal;
import java.util.List;

public record CartResponse(List<CartItemResponse> items, BigDecimal total, int articleCount) {
}
