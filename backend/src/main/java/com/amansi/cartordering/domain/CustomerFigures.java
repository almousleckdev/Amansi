package com.amansi.cartordering.domain;

public record CustomerFigures(long unique, long newCustomers) {

    public long returning() {
        return unique - newCustomers;
    }
}
