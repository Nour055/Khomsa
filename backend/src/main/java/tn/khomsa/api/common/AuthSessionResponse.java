package tn.khomsa.api.common;

public record AuthSessionResponse(String token, UserProfile user) {
}
