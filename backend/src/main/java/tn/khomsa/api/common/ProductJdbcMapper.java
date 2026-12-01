package tn.khomsa.api.common;

import java.sql.ResultSet;
import java.sql.SQLException;
import tn.khomsa.api.catalog.ProductResponse;

final class ProductJdbcMapper {
    private ProductJdbcMapper() { }

    static ProductResponse from(ResultSet rs) throws SQLException {
        return new ProductResponse(
                rs.getLong("id"), rs.getString("name"), rs.getString("description"),
                rs.getBigDecimal("price"), rs.getString("image_url"), rs.getString("image_credit"),
                rs.getString("cultural_story"), rs.getString("cultural_source_url"),
                rs.getBoolean("is_demo"), rs.getBoolean("available"), rs.getInt("stock"),
                rs.getInt("popularity_score"), rs.getTimestamp("created_at").toInstant(),
                rs.getLong("governorate_id"), rs.getString("governorate_name"),
                rs.getLong("category_id"), rs.getString("category_name"));
    }
}
