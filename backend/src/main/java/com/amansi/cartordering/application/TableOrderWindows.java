package com.amansi.cartordering.application;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.time.Duration;

@Component
public class TableOrderWindows {

    private final Duration payment;
    private final VendorResponseWindow answer;

    public TableOrderWindows(
            VendorResponseWindow answer, @Value("${amansi.orders.payment-expiry-minutes:15}") long paymentMinutes) {
        this.answer = answer;
        this.payment = Duration.ofMinutes(paymentMinutes);
    }

    public Duration payment() {
        return payment;
    }

    public Duration answer() {
        return answer.duration();
    }
}
