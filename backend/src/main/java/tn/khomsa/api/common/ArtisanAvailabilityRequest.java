package tn.khomsa.api.common;

import jakarta.validation.constraints.NotNull;

public record ArtisanAvailabilityRequest(@NotNull Boolean available) {
}
