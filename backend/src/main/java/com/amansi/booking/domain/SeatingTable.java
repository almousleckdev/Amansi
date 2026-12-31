package com.amansi.booking.domain;

import java.util.UUID;

public record SeatingTable(UUID id, int number, int seats) {
}
