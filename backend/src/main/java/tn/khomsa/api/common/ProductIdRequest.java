package tn.khomsa.api.common;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

public record ProductIdRequest(@NotNull @Positive Long productId) {
}
