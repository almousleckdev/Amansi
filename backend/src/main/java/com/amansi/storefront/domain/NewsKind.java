package com.amansi.storefront.domain;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum NewsKind {
    OPENING(1),
    PROMOTION(2);

    private final int perWeek;

    NewsKind(int perWeek) {
        this.perWeek = perWeek;
    }

    public int perWeek() {
        return perWeek;
    }
}
