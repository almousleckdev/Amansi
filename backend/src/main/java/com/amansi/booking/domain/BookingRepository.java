package com.amansi.booking.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public interface BookingRepository {

    void insert(Booking booking, Instant slotStart);

    Optional<Booking> findById(UUID id);

    boolean update(Booking booking, BookingStatus previousStatus);

    boolean revise(Booking booking, BookingStatus previousStatus, Instant slotStart);

    Page<Booking> listForCustomer(@Nullable UUID locationId, PageRequest pageRequest);

    Page<Booking> listForBusiness(VendorBookingView view, Instant now, PageRequest pageRequest);

    Map<VendorBookingView, Long> countsForBusiness(Instant now);

    void lockSlot(UUID locationId, BookingSlot slot);
}
