package com.amansi.chat.domain;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum CallOutcome {
    ANSWERED,
    REJECTED,
    MISSED,
    FAILED
}
