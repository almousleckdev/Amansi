package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingRepository;
import com.amansi.booking.domain.BookingSlot;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Map;
import java.util.UUID;

@Service
public class BookingTransactions {

    private final BookingRepository repository;
    private final Clock clock;

    public BookingTransactions(BookingRepository repository, Clock clock) {
        this.repository = repository;
        this.clock = clock;
    }

    @Transactional
    @CustomerScoped
    public Booking insert(Booking booking, BookingSlot slot) {
        try {
            repository.insert(booking, slot.start());
        } catch (DuplicateKeyException duplicate) {
            throw new ConflictException(
                "you already have a booking at this restaurant for that time", "BOOKING_ALREADY_BOOKED", Map.of());
        }
        return booking;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Page<Booking> list(@Nullable UUID locationId, PageRequest pageRequest) {
        return repository.listForCustomer(locationId, pageRequest);
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Booking get(UUID bookingId) {
        return repository.findById(bookingId).orElseThrow(() -> new ResourceNotFoundException("booking not found"));
    }

    @Transactional
    @CustomerScoped
    public Booking cancel(UUID bookingId) {
        var booking = repository.findById(bookingId)
            .orElseThrow(() -> new ResourceNotFoundException("booking not found"));
        var previous = booking.status();
        booking.cancelByCustomer(clock.instant());
        if (!repository.update(booking, previous)) {
            throw new ConflictException("the booking changed while it was being updated, please refresh");
        }
        return booking;
    }
}
