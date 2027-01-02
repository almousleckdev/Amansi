package com.amansi.booking.application;

import com.amansi.booking.domain.GuestVisitReader;
import com.amansi.platform.tenancy.TenantScoped;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
@Service
public class MissedBookingQuery {

    private final GuestVisitReader guests;

    MissedBookingQuery(GuestVisitReader guests) {
        this.guests = guests;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public int missedBy(UUID customerId, Instant start) {
        return guests.missedBy(customerId, start);
    }
}
