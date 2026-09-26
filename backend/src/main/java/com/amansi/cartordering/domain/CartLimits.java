package com.amansi.cartordering.domain;

public record CartLimits(int maxQuantityPerLine, int maxLines) {

    public CartLimits {
        if (maxQuantityPerLine < 1 || maxLines < 1) {
            throw new IllegalArgumentException("cart limits must be positive");
        }
    }
}
