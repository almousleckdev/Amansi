package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.IphoneActivityPush;
import com.amansi.notifications.domain.OrderProgressCard;
import com.amansi.notifications.domain.PushOutcome;

import java.time.Duration;
import java.util.HashMap;
import java.util.Map;
import java.util.Objects;

class AppleActivityClient implements IphoneActivityPush {

    private static final Duration FRESH_FOR = Duration.ofHours(1);
    private static final String ATTRIBUTES_TYPE = "OrderProgressAttributes";

    private final ApplePushProperties properties;
    private final ApplePushConnection apple;

    AppleActivityClient(ApplePushProperties properties, ApplePushConnection apple) {
        this.properties = properties;
        this.apple = apple;
    }

    @Override
    public PushOutcome start(AppleActivityToken token, OrderProgressCard card) {
        var aps = apsOf("start", card);
        aps.put("attributes-type", ATTRIBUTES_TYPE);
        aps.put("attributes", Map.of("orderId", card.orderId().toString()));
        aps.put("alert", Map.of("title", card.title(), "body", Objects.requireNonNullElse(card.detail(), "")));
        return deliver(token, card, aps);
    }

    @Override
    public PushOutcome update(AppleActivityToken token, OrderProgressCard card) {
        var aps = apsOf(card.isClosed() ? "end" : "update", card);
        if (card.isClosed()) {
            aps.put("dismissal-date", card.updatedAt().getEpochSecond());
        }
        return deliver(token, card, aps);
    }

    private PushOutcome deliver(AppleActivityToken token, OrderProgressCard card, Map<String, Object> aps) {
        return apple.deliver(new ApplePush(
            "the progress of order " + card.orderId(), token.value(), token.environment(), "liveactivity",
            properties.customerAppId() + ".push-type.liveactivity", card.updatedAt().plus(FRESH_FOR),
            Map.of("aps", aps)));
    }

    private static Map<String, Object> apsOf(String event, OrderProgressCard card) {
        var aps = new HashMap<String, Object>();
        aps.put("timestamp", card.updatedAt().getEpochSecond());
        aps.put("event", event);
        aps.put("stale-date", card.updatedAt().plus(FRESH_FOR).getEpochSecond());
        aps.put("content-state", stateOf(card));
        return aps;
    }

    private static Map<String, Object> stateOf(OrderProgressCard card) {
        var state = new HashMap<String, Object>();
        state.put("stage", card.stage().name());
        state.put("title", card.title());
        state.put("percent", card.stage().percent());
        if (card.detail() != null) {
            state.put("detail", card.detail());
        }
        return state;
    }
}
