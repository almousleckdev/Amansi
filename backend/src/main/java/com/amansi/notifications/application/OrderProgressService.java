package com.amansi.notifications.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.IphoneActivityDevice;
import com.amansi.notifications.domain.OrderActivity;
import com.amansi.notifications.domain.OrderActivityRepository;
import com.amansi.notifications.domain.OrderProgressCard;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.api.SessionReplacedException;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.UUID;

@Service
public class OrderProgressService {

    private final OrderProgressCards cards;
    private final OrderProgressPusher pusher;
    private final OrderActivityRepository activities;
    private final TokenService sessions;
    private final Clock clock;

    OrderProgressService(
            OrderProgressCards cards, OrderProgressPusher pusher, OrderActivityRepository activities,
            TokenService sessions, Clock clock) {
        this.cards = cards;
        this.pusher = pusher;
        this.activities = activities;
        this.sessions = sessions;
        this.clock = clock;
    }

    public OrderProgressCard cardOf(UUID customerId, UUID orderId, String language) {
        requireOwn(customerId, orderId);
        return cards.cardOf(orderId, language).orElseThrow(OrderProgressService::notFound);
    }

    public void registerDevice(UUID customerId, AppleActivityToken token) {
        activities.saveDevice(new IphoneActivityDevice(customerId, token, sessionOf(customerId), clock.instant()));
    }

    public void registerActivity(UUID customerId, UUID orderId, AppleActivityToken token) {
        requireOwn(customerId, orderId);
        activities.save(new OrderActivity(orderId, customerId, token, sessionOf(customerId), clock.instant()));
        pusher.push(orderId);
    }

    private String sessionOf(UUID customerId) {
        return sessions.currentSessionId(customerId, ActorType.CUSTOMER).orElseThrow(SessionReplacedException::new);
    }

    private void requireOwn(UUID customerId, UUID orderId) {
        cards.customerOf(orderId).filter(customerId::equals).orElseThrow(OrderProgressService::notFound);
    }

    private static ResourceNotFoundException notFound() {
        return new ResourceNotFoundException("order not found");
    }
}
