package com.amansi.chat.domain;

import java.util.UUID;

public record Party(PartyRole role, UUID id) {

    public static final UUID SUPPORT_ID = new UUID(0L, 0L);

    public Party {
        if (role == null || id == null) {
            throw new IllegalArgumentException("a party needs a role and an id");
        }
        if ((role == PartyRole.SUPPORT) != SUPPORT_ID.equals(id)) {
            throw new IllegalArgumentException("only the support party uses the support id");
        }
    }

    public static Party customer(UUID customerId) {
        return new Party(PartyRole.CUSTOMER, customerId);
    }

    public static Party vendor(UUID businessId) {
        return new Party(PartyRole.VENDOR, businessId);
    }

    public static Party rider(UUID riderId) {
        return new Party(PartyRole.RIDER, riderId);
    }

    public static Party support() {
        return new Party(PartyRole.SUPPORT, SUPPORT_ID);
    }

    public boolean isSupport() {
        return role == PartyRole.SUPPORT;
    }

    public String topic() {
        return "/topic/chat.party." + role.name() + "." + id;
    }
}
