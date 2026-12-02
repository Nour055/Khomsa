package tn.khomsa.api.catalog;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ProductRepository extends JpaRepository<Product, Long> {

    @Query("select p from Product p join fetch p.governorate join fetch p.category where p.id = :id and p.active = true")
    Optional<Product> findCatalogProductById(@Param("id") Long id);

    @Query(value = """
            select p from Product p
            join fetch p.governorate
            join fetch p.category
            where p.active = true
              and (:keyword is null or lower(p.name) like lower(concat('%', :keyword, '%'))
                   or lower(p.description) like lower(concat('%', :keyword, '%'))
                   or lower(p.culturalStory) like lower(concat('%', :keyword, '%')))
              and (:governorateId is null or p.governorate.id = :governorateId)
              and (:categoryId is null or p.category.id = :categoryId)
              and (:minPrice is null or p.price >= :minPrice)
              and (:maxPrice is null or p.price <= :maxPrice)
              and (:available is null or p.available = :available)
            """,
            countQuery = """
                    select count(p) from Product p
                    where p.active = true
                      and (:keyword is null or lower(p.name) like lower(concat('%', :keyword, '%'))
                           or lower(p.description) like lower(concat('%', :keyword, '%'))
                           or lower(p.culturalStory) like lower(concat('%', :keyword, '%')))
                      and (:governorateId is null or p.governorate.id = :governorateId)
                      and (:categoryId is null or p.category.id = :categoryId)
                      and (:minPrice is null or p.price >= :minPrice)
                      and (:maxPrice is null or p.price <= :maxPrice)
                      and (:available is null or p.available = :available)
                    """)
    Page<Product> searchCatalog(
            @Param("keyword") String keyword,
            @Param("governorateId") Long governorateId,
            @Param("categoryId") Long categoryId,
            @Param("minPrice") BigDecimal minPrice,
            @Param("maxPrice") BigDecimal maxPrice,
            @Param("available") Boolean available,
            Pageable pageable);
}
