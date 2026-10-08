package com.amansi.chat.domain;

import java.util.Optional;

public enum ConversationKind {
    CUSTOMER_VENDOR(PartyRole.CUSTOMER, PartyRole.VENDOR),
    VENDOR_RIDER(PartyRole.VENDOR, PartyRole.RIDER),
    CUSTOMER_RIDER(PartyRole.CUSTOMER, PartyRole.RIDER),
    SUPPORT(null, PartyRole.SUPPORT);

    private final PartyRole first;
    private final PartyRole second;

    ConversationKind(PartyRole first, PartyRole second) {
        this.first = first;
        this.second = second;
    }

    public static Optional<ConversationKind> between(PartyRole one, PartyRole other) {
        for (var kind : values()) {
            if (kind != SUPPORT && kind.pairs(one, other)) {
                return Optional.of(kind);
            }
        }
        return Optional.empty();
    }

    public boolean isOrderScoped() {
        return this != SUPPORT;
    }

    public boolean involvesRider() {
        return this == VENDOR_RIDER || this == CUSTOMER_RIDER;
    }

    private boolean pairs(PartyRole one, PartyRole other) {
        return (first == one && second == other) || (first == other && second == one);
    }
}
