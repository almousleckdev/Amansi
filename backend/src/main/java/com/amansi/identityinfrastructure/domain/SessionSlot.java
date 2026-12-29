package com.amansi.identityinfrastructure.domain;

public enum SessionSlot {
    MAIN,
    PHONE;

    public boolean isAvailableTo(ActorType actorType) {
        return this == MAIN || actorType == ActorType.VENDOR_STAFF;
    }
}
