package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.IphoneActivityPush;
import com.amansi.notifications.domain.ProgressCard;
import com.amansi.notifications.domain.ProgressSubject;
import com.amansi.notifications.domain.PushOutcome;

import java.util.HashMap;
import java.util.Map;
import java.util.Objects;

class AppleActivityClient implements IphoneActivityPush {

    private static final String ATTRIBUTES_TYPE = "OrderProgressAttributes";

    private final ApplePushProperties properties;
    private final ApplePushConnection apple;

    AppleActivityClient(ApplePushProperties properties, ApplePushConnection apple) {
        this.properties = properties;
        this.apple = apple;
    }

    @Override
    public PushOutcome start(AppleActivityToken token, ProgressCard card) {
        var aps = apsOf("start", card);
        aps.put("attributes-type", ATTRIBUTES_TYPE);
        aps.put("attributes", attributesOf(card));
        aps.put("alert", alertOf(card));
        return deliver(token, card, aps);
    }

    @Override
    public PushOutcome update(AppleActivityToken token, ProgressCard card, boolean withSound) {
        var aps = apsOf(card.isClosed() ? "end" : "update", card);
        if (card.isClosed()) {
            aps.put("dismissal-date", card.updatedAt().getEpochSecond());
        }
        if (withSound) {
            aps.put("alert", alertOf(card));
            aps.put("sound", "default");
        }
        return deliver(token, card, aps);
    }

    private PushOutcome deliver(AppleActivityToken token, ProgressCard card, Map<String, Object> aps) {
        return apple.deliver(new ApplePush(
            "the progress of " + card.subject() + " " + card.id(), token.value(), token.environment(), "liveactivity",
            properties.customerAppId() + ".push-type.liveactivity", card.freshUntil(),
            Map.of("aps", aps)));
    }

    private static Map<String, String> attributesOf(ProgressCard card) {
        var id = card.id().toString();
        return card.subject() == ProgressSubject.ORDER
            ? Map.of("orderId", id) : Map.of("orderId", id, "subject", card.subject().name());
    }

    private static Map<String, String> alertOf(ProgressCard card) {
        return Map.of("title", card.title(), "body", Objects.requireNonNullElse(card.detail(), ""));
    }

    private static Map<String, Object> apsOf(String event, ProgressCard card) {
        var aps = new HashMap<String, Object>();
        aps.put("timestamp", card.updatedAt().getEpochSecond());
        aps.put("event", event);
        aps.put("stale-date", card.freshUntil().getEpochSecond());
        aps.put("content-state", stateOf(card));
        return aps;
    }

    private static Map<String, Object> stateOf(ProgressCard card) {
        var state = new HashMap<String, Object>();
        state.put("stage", card.stage().name());
        state.put("title", card.title());
        state.put("percent", card.stage().percent());
        if (card.detail() != null) {
            state.put("detail", card.detail());
        }
        var countdownTo = card.countdownTo();
        if (countdownTo != null) {
            state.put("countdownTo", countdownTo.getEpochSecond());
        }
        return state;
    }
}
