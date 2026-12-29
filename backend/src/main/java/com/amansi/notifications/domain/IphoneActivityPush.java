package com.amansi.notifications.domain;

public interface IphoneActivityPush {

    PushOutcome start(AppleActivityToken token, OrderProgressCard card);

    PushOutcome update(AppleActivityToken token, OrderProgressCard card);
}
