package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.IphoneActivityPush;
import com.amansi.notifications.domain.OrderProgressCard;
import com.amansi.notifications.domain.PushOutcome;

class UnavailableIphoneActivityPush implements IphoneActivityPush {

    @Override
    public PushOutcome start(AppleActivityToken token, OrderProgressCard card) {
        return PushOutcome.FAILED;
    }

    @Override
    public PushOutcome update(AppleActivityToken token, OrderProgressCard card) {
        return PushOutcome.FAILED;
    }
}
