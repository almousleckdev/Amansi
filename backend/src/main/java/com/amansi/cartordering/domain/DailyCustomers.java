package com.amansi.cartordering.domain;

import java.time.LocalDate;

public record DailyCustomers(LocalDate date, long newCustomers, long returningCustomers) {
}
