package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingHorizon;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.Duration;

@Configuration
class BookingPolicyConfiguration {

    @Bean
    BookingHorizon bookingHorizon(@Value("${amansi.booking.max-lead-days:60}") int maxLeadDays) {
        return new BookingHorizon(Duration.ofDays(maxLeadDays));
    }
}
