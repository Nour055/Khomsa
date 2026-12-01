package tn.khomsa.api.catalog;

import java.util.List;
import org.springframework.data.domain.Page;

public record CatalogPageResponse(
        List<ProductResponse> products,
        int page,
        int size,
        long totalElements,
        int totalPages) {

    public static CatalogPageResponse from(Page<Product> result) {
        return new CatalogPageResponse(
                result.getContent().stream().map(ProductResponse::from).toList(),
                result.getNumber(),
                result.getSize(),
                result.getTotalElements(),
                result.getTotalPages());
    }
}
