package tn.khomsa.api.common;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ArtisanCategoryRequest(@NotBlank @Size(max = 100) String name) {
}
