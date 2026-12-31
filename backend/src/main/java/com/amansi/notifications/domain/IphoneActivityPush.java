package com.amansi.notifications.domain;

public interface IphoneActivityPush {

    PushOutcome start(AppleActivityToken token, ProgressCard card);

    PushOutcome update(AppleActivityToken token, ProgressCard card, boolean withSound);
}
