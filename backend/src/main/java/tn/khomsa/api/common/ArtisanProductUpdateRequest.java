package tn.khomsa.api.common;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;

public record ArtisanProductUpdateRequest(
        @NotBlank @Size(max = 180) String name,
        @NotNull @DecimalMin("0.01") @Digits(integer = 8, fraction = 2) BigDecimal price,
        @NotBlank @Size(max = 1_100_000) String imageUrl,
        @Min(0) int stock) {
}
