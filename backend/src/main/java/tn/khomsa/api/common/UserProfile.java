package tn.khomsa.api.common;

public record UserProfile(Long id, String email, String fullName, String phone,
        String role, Long artisanId) {
}
