package tn.khomsa.api.common;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

public record CartItemRequest(@NotNull @Min(1) Long productId, @Min(1) int quantity) {
}
