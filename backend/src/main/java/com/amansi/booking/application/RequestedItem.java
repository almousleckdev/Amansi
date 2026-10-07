package com.amansi.booking.application;

import java.util.List;
import java.util.UUID;

public record RequestedItem(UUID productId, List<UUID> optionIds, int quantity) {
}
