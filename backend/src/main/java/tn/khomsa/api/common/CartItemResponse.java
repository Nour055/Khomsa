package tn.khomsa.api.common;

import java.math.BigDecimal;
import tn.khomsa.api.catalog.ProductResponse;

public record CartItemResponse(ProductResponse product, int quantity, BigDecimal lineTotal) {
}
