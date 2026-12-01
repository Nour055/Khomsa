package tn.khomsa.api.common;

import java.util.List;

public record AdminDashboardResponse(
        AdminStatisticsResponse statistics,
        List<AdminUserResponse> users,
        List<AdminOrderResponse> orders) {
}
