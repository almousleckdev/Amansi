package com.amansi.notifications.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.DeviceToken;
import com.amansi.notifications.domain.DeviceTokenRepository;
import com.amansi.notifications.domain.IphoneActivityPush;
import com.amansi.notifications.domain.OrderActivity;
import com.amansi.notifications.domain.OrderActivityRepository;
import com.amansi.notifications.domain.OrderProgressCard;
import com.amansi.notifications.domain.PushAlertKind;
import com.amansi.notifications.domain.PushMessage;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.notifications.domain.PushSender;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.util.HashMap;
import java.util.UUID;

@Component
class OrderProgressPusher {

    static final String TYPE = "ORDER_PROGRESS";
    private static final Logger LOG = LoggerFactory.getLogger(OrderProgressPusher.class);
    private static final int LIFETIME_SECONDS = 3_600;
    private static final Duration FORGET_AFTER = Duration.ofDays(1);

    private final OrderProgressCards cards;
    private final DeviceTokenRepository devices;
    private final OrderActivityRepository activities;
    private final PushSender androids;
    private final IphoneActivityPush iphones;
    private final TokenService sessions;

    OrderProgressPusher(
            OrderProgressCards cards, DeviceTokenRepository devices, OrderActivityRepository activities,
            PushSender androids, IphoneActivityPush iphones, TokenService sessions) {
        this.cards = cards;
        this.devices = devices;
        this.activities = activities;
        this.androids = androids;
        this.iphones = iphones;
        this.sessions = sessions;
    }

    void push(UUID orderId) {
        try {
            cards.customerOf(orderId).ifPresent(customerId -> devices.findByRecipient(customerId)
                .forEach(device -> cards.cardOf(orderId, device.locale()).ifPresent(card -> pushTo(device, card))));
        } catch (RuntimeException failure) {
            LOG.warn("the progress of order {} was not pushed", orderId, failure);
        }
    }

    private void pushTo(DeviceToken device, OrderProgressCard card) {
        switch (device.platform()) {
            case ANDROID -> pushToAndroid(device, card);
            case IOS -> pushToIphone(device.accountId(), card);
            case WEB -> LOG.debug("a browser shows no order progress");
        }
    }

    private void pushToAndroid(DeviceToken device, OrderProgressCard card) {
        var data = new HashMap<String, String>();
        data.put("type", TYPE);
        data.put("orderId", card.orderId().toString());
        data.put("stage", card.stage().name());
        data.put("percent", Integer.toString(card.stage().percent()));
        data.put("headline", card.title());
        if (card.detail() != null) {
            data.put("detail", card.detail());
        }
        data.put("updatedAt", Long.toString(card.updatedAt().toEpochMilli()));
        var outcome = androids.send(
            device.token(), PushPlatform.ANDROID, new PushMessage("", "", data, LIFETIME_SECONDS, PushAlertKind.SILENT));
        LOG.info("progress {} of order {} to an android: {}", card.stage(), card.orderId(), outcome);
        if (outcome == PushOutcome.TOKEN_INVALID) {
            devices.deleteByToken(device.token());
        }
    }

    private void pushToIphone(UUID accountId, OrderProgressCard card) {
        var session = sessions.currentSessionId(accountId, ActorType.CUSTOMER).orElse(null);
        if (session == null) {
            return;
        }
        var activity = activities.find(card.orderId()).filter(found -> session.equals(found.sessionId()));
        if (activity.isPresent()) {
            var token = activity.get().token();
            if (token != null) {
                update(token, card);
            }
            return;
        }
        if (!card.isClosed()) {
            start(accountId, session, card);
        }
    }

    private void update(AppleActivityToken token, OrderProgressCard card) {
        var outcome = iphones.update(token, card);
        LOG.info("progress {} of order {} to an iphone: {}", card.stage(), card.orderId(), outcome);
        if (outcome == PushOutcome.TOKEN_INVALID || (card.isClosed() && outcome == PushOutcome.DELIVERED)) {
            activities.delete(card.orderId());
        }
    }

    private void start(UUID accountId, String session, OrderProgressCard card) {
        activities.deleteOlderThan(card.updatedAt().minus(FORGET_AFTER));
        activities.deviceOf(accountId).filter(device -> session.equals(device.sessionId())).ifPresent(device -> {
            var claim = new OrderActivity(card.orderId(), accountId, null, session, card.updatedAt());
            if (!activities.claimStart(claim)) {
                return;
            }
            var outcome = iphones.start(device.token(), card);
            LOG.info("progress of order {} started on an iphone: {}", card.orderId(), outcome);
            if (outcome != PushOutcome.DELIVERED) {
                activities.delete(card.orderId());
            }
            if (outcome == PushOutcome.TOKEN_INVALID) {
                activities.deleteByToken(device.token().value());
            }
        });
    }
}
