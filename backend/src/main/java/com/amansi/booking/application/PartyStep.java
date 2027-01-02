package com.amansi.booking.application;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum PartyStep {
    ASKED,
    STILL_WAITING,
    PROPOSED,
    DECLINED,
    ACCEPTED,
    CANCELLED,
    UNANSWERED
}
