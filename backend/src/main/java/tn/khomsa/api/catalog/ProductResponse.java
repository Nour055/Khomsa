package tn.khomsa.api.catalog;

import java.math.BigDecimal;
import java.time.Instant;

public record ProductResponse(
        Long id,
        String name,
        String description,
        BigDecimal price,
        String imageUrl,
        String imageCredit,
        String culturalStory,
        String culturalSourceUrl,
        boolean demo,
        boolean available,
        int stock,
        int popularityScore,
        Instant createdAt,
        Long governorateId,
        String governorateName,
        Long categoryId,
        String categoryName) {

    public static ProductResponse from(Product product) {
        return new ProductResponse(
                product.getId(),
                product.getName(),
                product.getDescription(),
                product.getPrice(),
                product.getImageUrl(),
                product.getImageCredit(),
                product.getCulturalStory(),
                product.getCulturalSourceUrl(),
                product.isDemo(),
                product.isAvailable(),
                product.getStock(),
                product.getPopularityScore(),
                product.getCreatedAt(),
                product.getGovernorate().getId(),
                product.getGovernorate().getName(),
                product.getCategory().getId(),
                product.getCategory().getName());
    }
}
