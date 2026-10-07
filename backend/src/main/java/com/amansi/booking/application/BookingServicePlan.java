package com.amansi.booking.application;

import com.amansi.booking.domain.BookingItem;
import com.amansi.booking.domain.BookingSlot;
import java.time.Instant;
import java.util.List;

record BookingServicePlan(Instant now, Instant startsAt, BookingSlot slot, List<BookingItem> items) {
}
