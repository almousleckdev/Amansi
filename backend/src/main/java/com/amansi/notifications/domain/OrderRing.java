package com.amansi.notifications.domain;

import java.util.UUID;

public record OrderRing(UUID orderId, UUID businessId, UUID notificationId, NotificationType type) {
}
