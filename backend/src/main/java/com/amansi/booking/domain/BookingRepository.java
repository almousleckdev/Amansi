package com.amansi.booking.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public interface BookingRepository {

    void insert(Booking booking, Instant slotStart);

    Optional<Booking> findById(UUID id);

    Optional<Booking> findByRequestId(UUID requestId);

    List<Booking> findAll(List<UUID> ids);

    boolean update(Booking booking, BookingStatus previousStatus);

    boolean revise(Booking booking, BookingStatus previousStatus, Instant slotStart);

    boolean saveOutcome(Booking booking);

    List<Booking> acceptedAt(UUID locationId, Instant from, Instant to);

    Page<Booking> listForCustomer(@Nullable UUID locationId, PageRequest pageRequest);

    Page<Booking> listForBusiness(VendorBookingView view, Instant now, PageRequest pageRequest);

    Map<VendorBookingView, Long> countsForBusiness(Instant now);

    void lockLocation(UUID locationId);
}
