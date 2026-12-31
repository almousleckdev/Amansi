package com.amansi.notifications.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.DeviceToken;
import com.amansi.notifications.domain.DeviceTokenRepository;
import com.amansi.notifications.domain.IphoneActivityPush;
import com.amansi.notifications.domain.ProgressActivity;
import com.amansi.notifications.domain.ProgressActivityRepository;
import com.amansi.notifications.domain.ProgressCard;
import com.amansi.notifications.domain.ProgressSubject;
import com.amansi.notifications.domain.PushAlertKind;
import com.amansi.notifications.domain.PushMessage;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.notifications.domain.PushSender;
import org.jspecify.annotations.Nullable;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;

@Component
class ProgressCardPusher {

    static final String ALERT_TYPE = "BOOKING_REMINDER";
    private static final Logger LOG = LoggerFactory.getLogger(ProgressCardPusher.class);
    private static final int LIFETIME_SECONDS = 3_600;
    private static final Duration FORGET_AFTER = Duration.ofDays(1);

    private final ProgressCardCatalog cards;
    private final DeviceTokenRepository devices;
    private final ProgressActivityRepository activities;
    private final PushSender phones;
    private final IphoneActivityPush iphones;
    private final TokenService sessions;

    ProgressCardPusher(
            ProgressCardCatalog cards, DeviceTokenRepository devices, ProgressActivityRepository activities,
            PushSender phones, IphoneActivityPush iphones, TokenService sessions) {
        this.cards = cards;
        this.devices = devices;
        this.activities = activities;
        this.phones = phones;
        this.iphones = iphones;
        this.sessions = sessions;
    }

    void push(ProgressSubject subject, UUID id) {
        push(subject, id, false);
    }

    void announce(ProgressSubject subject, UUID id) {
        push(subject, id, true);
    }

    private void push(ProgressSubject subject, UUID id, boolean announced) {
        try {
            cards.customerOf(subject, id).ifPresent(customerId -> devices.findByRecipient(customerId)
                .forEach(device -> cards.cardOf(subject, id, device.locale())
                    .ifPresent(card -> pushTo(device, card, announced))));
        } catch (RuntimeException failure) {
            LOG.warn("the progress of {} {} was not pushed", subject, id, failure);
        }
    }

    private void pushTo(DeviceToken device, ProgressCard card, boolean announced) {
        switch (device.platform()) {
            case ANDROID -> pushToAndroid(device, card, announced);
            case IOS -> {
                if (!pushToIphone(device.accountId(), card, announced) && announced && !card.isClosed()) {
                    alertWithoutCard(device, card);
                }
            }
            case WEB -> LOG.debug("a browser shows no progress card");
        }
    }

    private void pushToAndroid(DeviceToken device, ProgressCard card, boolean announced) {
        var data = new HashMap<String, String>();
        data.put("type", card.subject().pushType());
        data.put(card.subject().idName(), card.id().toString());
        data.put("stage", card.stage().name());
        data.put("percent", Integer.toString(card.stage().percent()));
        data.put("headline", card.title());
        if (card.detail() != null) {
            data.put("detail", card.detail());
        }
        putMoment(data, "countdownTo", card.countdownTo());
        putMoment(data, "shownUntil", card.shownUntil());
        if (announced && card.stage().isUrgent()) {
            data.put("sound", "true");
        }
        data.put("updatedAt", Long.toString(card.updatedAt().toEpochMilli()));
        send(device, card, new PushMessage("", "", data, LIFETIME_SECONDS, PushAlertKind.SILENT));
    }

    private static void putMoment(Map<String, String> data, String name, @Nullable Instant moment) {
        if (moment != null) {
            data.put(name, Long.toString(moment.toEpochMilli()));
        }
    }

    private void alertWithoutCard(DeviceToken device, ProgressCard card) {
        var data = Map.of("type", ALERT_TYPE, card.subject().idName(), card.id().toString());
        send(device, card, new PushMessage(
            card.title(), Objects.requireNonNullElse(card.detail(), ""), data, LIFETIME_SECONDS, PushAlertKind.STANDARD));
    }

    private void send(DeviceToken device, ProgressCard card, PushMessage message) {
        var outcome = phones.send(device.token(), device.platform(), message);
        LOG.info("progress {} of {} {} to a {} phone: {}", card.stage(), card.subject(), card.id(), device.platform(), outcome);
        if (outcome == PushOutcome.TOKEN_INVALID) {
            devices.deleteByToken(device.token());
        }
    }

    private boolean pushToIphone(UUID accountId, ProgressCard card, boolean announced) {
        var session = sessions.currentSessionId(accountId, ActorType.CUSTOMER).orElse(null);
        if (session == null) {
            return true;
        }
        var activity = activities.find(card.id()).filter(found -> session.equals(found.sessionId()));
        if (activity.isPresent()) {
            var token = activity.get().token();
            return token != null && update(token, card, announced && card.stage().isUrgent());
        }
        return !card.isClosed() && start(accountId, session, card);
    }

    private boolean update(AppleActivityToken token, ProgressCard card, boolean withSound) {
        var outcome = iphones.update(token, card, withSound);
        LOG.info("progress {} of {} {} to an iphone: {}", card.stage(), card.subject(), card.id(), outcome);
        if (outcome == PushOutcome.TOKEN_INVALID || (card.isClosed() && outcome == PushOutcome.DELIVERED)) {
            activities.delete(card.id());
        }
        return outcome == PushOutcome.DELIVERED;
    }

    private boolean start(UUID accountId, String session, ProgressCard card) {
        activities.deleteOlderThan(card.updatedAt().minus(FORGET_AFTER));
        var device = activities.deviceOf(accountId).filter(found -> session.equals(found.sessionId())).orElse(null);
        if (device == null
                || !activities.claimStart(new ProgressActivity(card.id(), accountId, null, session, card.updatedAt()))) {
            return false;
        }
        var outcome = iphones.start(device.token(), card);
        LOG.info("progress of {} {} started on an iphone: {}", card.subject(), card.id(), outcome);
        if (outcome != PushOutcome.DELIVERED) {
            activities.delete(card.id());
        }
        if (outcome == PushOutcome.TOKEN_INVALID) {
            activities.deleteByToken(device.token().value());
        }
        return outcome == PushOutcome.DELIVERED;
    }
}
