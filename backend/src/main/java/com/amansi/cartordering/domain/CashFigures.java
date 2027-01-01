package com.amansi.cartordering.domain;

public record CashFigures(long collections, long collected, long reversed, long visitsLeftUnpaid, long leftUnpaid) {

    public long kept() {
        return collected - reversed;
    }
}
