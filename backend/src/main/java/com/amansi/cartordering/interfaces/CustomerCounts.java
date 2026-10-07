package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.CustomerFigures;

public record CustomerCounts(long unique, long newCustomers, long returning) {

    static CustomerCounts of(CustomerFigures figures) {
        return new CustomerCounts(figures.unique(), figures.newCustomers(), figures.returning());
    }
}
