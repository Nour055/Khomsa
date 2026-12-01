package tn.khomsa.api.common;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;

public record ArtisanProductRequest(
        @NotBlank @Size(max = 180) String name,
        @NotBlank @Size(max = 2000) String description,
        @NotNull @DecimalMin("0.01") @Digits(integer = 8, fraction = 2) BigDecimal price,
        @NotBlank @Size(max = 1_100_000) String imageUrl,
        @Size(max = 500) String imageCredit,
        @Size(max = 3000) String culturalStory,
        @Size(max = 1000) String culturalSourceUrl,
        @Min(0) int stock,
        boolean available,
        @NotNull @Positive Long governorateId,
        @NotNull @Positive Long categoryId) {
}
