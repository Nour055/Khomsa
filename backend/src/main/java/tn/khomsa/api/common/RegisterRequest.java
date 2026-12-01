package tn.khomsa.api.common;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import jakarta.validation.constraints.Pattern;

public record RegisterRequest(
        @NotBlank @Size(max = 180) String fullName,
        @NotBlank @Email @Size(max = 254) String email,
        @NotBlank @Size(min = 8, max = 72) String password,
        @Size(max = 40) String phone,
        @Pattern(regexp = "VISITEUR|ARTISAN") String role,
        @Size(max = 180) String artisanLocation) {
}
