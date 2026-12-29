package com.amansi.notifications.interfaces;

import com.amansi.notifications.domain.OrderProgressCard;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record OrderProgressResponse(
    UUID orderId, String stage, int percent, String headline, @Nullable String detail, long updatedAt) {

    static OrderProgressResponse from(OrderProgressCard card) {
        return new OrderProgressResponse(
            card.orderId(), card.stage().name(), card.stage().percent(), card.title(), card.detail(),
            card.updatedAt().toEpochMilli());
    }
}
