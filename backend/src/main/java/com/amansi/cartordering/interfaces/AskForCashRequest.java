package com.amansi.cartordering.interfaces;

import org.jspecify.annotations.Nullable;

public record AskForCashRequest(@Nullable Boolean wholeTable) {

    boolean forTheWholeTable() {
        return wholeTable == null || wholeTable;
    }
}
