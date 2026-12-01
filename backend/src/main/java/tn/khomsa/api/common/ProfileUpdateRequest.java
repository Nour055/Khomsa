package tn.khomsa.api.common;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ProfileUpdateRequest(
        @NotBlank @Size(max = 180) String fullName,
        @Size(max = 40) String phone) {
}
