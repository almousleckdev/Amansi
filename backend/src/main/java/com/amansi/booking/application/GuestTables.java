package com.amansi.booking.application;

import com.amansi.vendormanagement.application.BookableTable;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public record GuestTables(Map<UUID, List<BookableTable>> tables, Map<UUID, Instant> moves) {
}
