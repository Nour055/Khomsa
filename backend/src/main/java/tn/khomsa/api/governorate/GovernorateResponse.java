package tn.khomsa.api.governorate;

public record GovernorateResponse(
        Long id,
        String name,
        String slug,
        String description,
        String culturalSummary,
        boolean demo) {

    public static GovernorateResponse from(Governorate governorate) {
        return new GovernorateResponse(
                governorate.getId(),
                governorate.getName(),
                governorate.getSlug(),
                governorate.getDescription(),
                governorate.getCulturalSummary(),
                governorate.isDemo());
    }
}
