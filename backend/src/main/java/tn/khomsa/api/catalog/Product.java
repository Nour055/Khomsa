package tn.khomsa.api.catalog;

import java.math.BigDecimal;
import java.time.Instant;
import tn.khomsa.api.governorate.Governorate;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "products")
public class Product {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 180)
    private String name;

    @Column(nullable = false, length = 2000)
    private String description;

    @Column(nullable = false, precision = 10, scale = 2)
    private BigDecimal price;

    @Column(name = "image_url", length = 1000)
    private String imageUrl;

    @Column(name = "image_credit", length = 500)
    private String imageCredit;

    @Column(name = "cultural_story", length = 3000)
    private String culturalStory;

    @Column(name = "cultural_source_url", length = 1000)
    private String culturalSourceUrl;

    @Column(name = "is_demo", nullable = false)
    private boolean demo;

    @Column(nullable = false)
    private boolean available;

    @Column(nullable = false)
    private int stock;

    @Column(name = "popularity_score", nullable = false)
    private int popularityScore;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "governorate_id", nullable = false)
    private Governorate governorate;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "category_id", nullable = false)
    private Category category;

    protected Product() {
    }

    public Long getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public String getDescription() {
        return description;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public String getImageCredit() {
        return imageCredit;
    }

    public String getCulturalStory() {
        return culturalStory;
    }

    public String getCulturalSourceUrl() {
        return culturalSourceUrl;
    }

    public boolean isDemo() {
        return demo;
    }

    public boolean isAvailable() {
        return available;
    }

    public int getStock() {
        return stock;
    }

    public int getPopularityScore() {
        return popularityScore;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public Governorate getGovernorate() {
        return governorate;
    }

    public Category getCategory() {
        return category;
    }
}
