package com.amansi.notifications.application;

import com.amansi.cartordering.application.OrderProgressPhase;
import com.amansi.cartordering.application.OrderProgressQuery;
import com.amansi.cartordering.application.OrderProgressView;
import com.amansi.deliverydispatch.application.DeliveryProgress;
import com.amansi.deliverydispatch.application.DeliveryProgressQuery;
import com.amansi.notifications.domain.OrderProgressCard;
import com.amansi.notifications.domain.OrderProgressStage;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.Optional;
import java.util.UUID;

@Component
class OrderProgressCards {

    private final OrderProgressQuery orders;
    private final DeliveryProgressQuery deliveries;
    private final OrderProgressTexts texts;
    private final Clock clock;

    OrderProgressCards(
            OrderProgressQuery orders, DeliveryProgressQuery deliveries, OrderProgressTexts texts, Clock clock) {
        this.orders = orders;
        this.deliveries = deliveries;
        this.texts = texts;
        this.clock = clock;
    }

    Optional<UUID> customerOf(UUID orderId) {
        return orders.find(orderId).map(OrderProgressView::customerId);
    }

    Optional<OrderProgressCard> cardOf(UUID orderId, String language) {
        var readAt = clock.instant();
        return orders.find(orderId)
            .filter(order -> order.phase() != OrderProgressPhase.NOT_STARTED)
            .map(order -> {
                var delivery = order.phase() == OrderProgressPhase.READY
                    ? deliveries.find(order.customerId(), orderId) : Optional.<DeliveryProgress>empty();
                var stage = stageOf(order.phase(), delivery);
                var arrival = delivery.map(DeliveryProgress::arrival).orElse(null);
                return new OrderProgressCard(
                    orderId, stage, texts.titleOf(stage, order.businessName(), language),
                    texts.detailOf(stage, order.businessName(), order.readyAt(), arrival, language), readAt);
            });
    }

    private static OrderProgressStage stageOf(OrderProgressPhase phase, Optional<DeliveryProgress> delivery) {
        return switch (phase) {
            case NOT_STARTED, COOKING -> OrderProgressStage.COOKING;
            case CLOSED -> OrderProgressStage.CLOSED;
            case READY -> delivery.map(OrderProgressCards::stageOf).orElse(OrderProgressStage.FINDING_RIDER);
        };
    }

    private static OrderProgressStage stageOf(DeliveryProgress delivery) {
        return switch (delivery.milestone()) {
            case RIDER_ASSIGNED -> OrderProgressStage.RIDER_TO_RESTAURANT;
            case ARRIVED_AT_RESTAURANT -> OrderProgressStage.RIDER_AT_RESTAURANT;
            case PICKED_UP -> OrderProgressStage.RIDER_COMING;
            case ARRIVED_AT_CUSTOMER -> OrderProgressStage.RIDER_ARRIVED;
        };
    }
}
