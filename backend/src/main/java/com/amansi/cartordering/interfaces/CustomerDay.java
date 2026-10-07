package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.DailyCustomers;
import java.time.LocalDate;
import java.util.List;

public record CustomerDay(LocalDate date, long newCustomers, long returningCustomers) {

    static List<CustomerDay> of(List<DailyCustomers> days) {
        return days.stream().map(d -> new CustomerDay(d.date(), d.newCustomers(), d.returningCustomers())).toList();
    }
}
