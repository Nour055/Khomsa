package tn.khomsa.api.common;

import jakarta.validation.constraints.Min;

public record QuantityRequest(@Min(1) int quantity) {
}
