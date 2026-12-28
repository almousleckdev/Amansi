package com.amansi.notifications.domain;

import com.amansi.identityinfrastructure.domain.ActorType;

public enum CallApp {
    CUSTOMER(ActorType.CUSTOMER),
    RIDER(ActorType.DRIVER);

    private final ActorType user;

    CallApp(ActorType user) {
        this.user = user;
    }

    public ActorType user() {
        return user;
    }
}
