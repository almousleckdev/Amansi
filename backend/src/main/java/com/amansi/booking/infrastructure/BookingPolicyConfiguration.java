package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingPolicy;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.Duration;

@Configuration
class BookingPolicyConfiguration {

    @Bean
    BookingPolicy bookingPolicy(
            @Value("${amansi.booking.min-lead-hours:2}") int minLeadHours,
            @Value("${amansi.booking.max-lead-days:60}") int maxLeadDays,
            @Value("${amansi.booking.max-party-size:20}") int maxPartySize,
            @Value("${amansi.booking.visit-minutes:120}") int visitMinutes) {
        return new BookingPolicy(
            Duration.ofHours(minLeadHours), Duration.ofDays(maxLeadDays), maxPartySize, Duration.ofMinutes(visitMinutes));
    }
}
