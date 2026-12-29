package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum OrderProgressPhase {
    NOT_STARTED,
    COOKING,
    READY,
    CLOSED
}
