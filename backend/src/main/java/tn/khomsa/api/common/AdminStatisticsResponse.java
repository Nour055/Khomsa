package tn.khomsa.api.common;

public record AdminStatisticsResponse(
        int totalUsers,
        int visitors,
        int artisans,
        int totalProducts,
        int ordersWaitingForArtisans,
        int ordersWaitingForAdmin,
        int ordersInDelivery,
        int arrivedOrders) {
}
