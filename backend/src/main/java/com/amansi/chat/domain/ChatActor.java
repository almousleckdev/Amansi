package com.amansi.chat.domain;

import java.util.UUID;

public record ChatActor(Party party, UUID accountId) {

    public static ChatActor customer(UUID customerId) {
        return new ChatActor(Party.customer(customerId), customerId);
    }

    public static ChatActor vendor(UUID businessId, UUID staffAccountId) {
        return new ChatActor(Party.vendor(businessId), staffAccountId);
    }

    public static ChatActor rider(UUID riderId) {
        return new ChatActor(Party.rider(riderId), riderId);
    }

    public static ChatActor support(UUID adminId) {
        return new ChatActor(Party.support(), adminId);
    }
}
