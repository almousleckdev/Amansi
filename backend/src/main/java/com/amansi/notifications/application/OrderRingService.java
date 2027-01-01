package com.amansi.notifications.application;

import com.amansi.cartordering.application.UnansweredOrders;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.notifications.domain.OrderRing;
import com.amansi.notifications.domain.OrderRingRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
class OrderRingService {

    private static final int RINGS_PER_RUN = 200;

    private final NotificationPublisher notifications;
    private final PushDispatcher push;
    private final OrderRingRepository rings;
    private final UnansweredOrders unanswered;
    private final Clock clock;
    private final Duration interval;

    OrderRingService(
            NotificationPublisher notifications, PushDispatcher push, OrderRingRepository rings,
            UnansweredOrders unanswered, Clock clock,
            @Value("${amansi.orders.ring-interval:PT2M}") Duration interval) {
        this.notifications = notifications;
        this.push = push;
        this.rings = rings;
        this.unanswered = unanswered;
        this.clock = clock;
        this.interval = interval;
    }

    void announce(UUID businessId, UUID orderId, NotificationType type, Map<String, String> details) {
        var now = clock.instant();
        var answerBy = unanswered.answerDeadlinesOf(Set.of(orderId)).get(orderId);
        var params = new HashMap<>(ringParams(orderId.toString(), answerBy, now));
        params.putAll(details);
        var notification = Notification.create(businessId, type, params, now);
        notifications.publish(notification);
        if (answerBy != null) {
            rings.start(new OrderRing(orderId, businessId, notification.id(), type), now.plus(interval));
        }
    }

    void ringAgain() {
        var now = clock.instant();
        var due = rings.claimDue(now, now.plus(interval), RINGS_PER_RUN);
        if (due.isEmpty()) {
            return;
        }
        var deadlines = unanswered.answerDeadlinesOf(due.stream().map(OrderRing::orderId).collect(Collectors.toSet()));
        due.forEach(ring -> ringOrStop(ring, deadlines.get(ring.orderId()), now));
    }

    private void ringOrStop(OrderRing ring, @Nullable Instant answerBy, Instant now) {
        if (answerBy == null) {
            rings.stop(ring.orderId());
            return;
        }
        push.pushToPhones(new Notification(
            ring.notificationId(), ring.businessId(), ring.type(),
            ringParams(ring.orderId().toString(), answerBy, now), now, null));
    }

    private static Map<String, String> ringParams(String orderId, @Nullable Instant answerBy, Instant now) {
        if (answerBy == null) {
            return Map.of("orderId", orderId);
        }
        var secondsLeft = Math.max(1, Duration.between(now, answerBy).toSeconds());
        return Map.of("orderId", orderId, PushMessageCatalog.RING_SECONDS, Long.toString(secondsLeft));
    }
}
