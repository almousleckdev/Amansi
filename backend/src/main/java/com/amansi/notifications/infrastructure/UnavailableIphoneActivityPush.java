package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.IphoneActivityPush;
import com.amansi.notifications.domain.ProgressCard;
import com.amansi.notifications.domain.PushOutcome;

class UnavailableIphoneActivityPush implements IphoneActivityPush {

    @Override
    public PushOutcome start(AppleActivityToken token, ProgressCard card) {
        return PushOutcome.FAILED;
    }

    @Override
    public PushOutcome update(AppleActivityToken token, ProgressCard card, boolean withSound) {
        return PushOutcome.FAILED;
    }
}
