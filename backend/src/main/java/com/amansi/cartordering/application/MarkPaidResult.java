package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum MarkPaidResult {
    PLACED,
    ALREADY_PLACED,
    NOT_PAYABLE
}
