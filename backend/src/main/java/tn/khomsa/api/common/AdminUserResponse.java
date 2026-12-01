package tn.khomsa.api.common;

public record AdminUserResponse(
        Long id,
        String fullName,
        String email,
        String phone,
        String role,
        String createdAt) {
}
