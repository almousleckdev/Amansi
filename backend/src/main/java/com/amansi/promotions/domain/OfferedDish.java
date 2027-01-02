package com.amansi.promotions.domain;

import java.util.UUID;

public record OfferedDish(UUID giftId, UUID productId, String name) {
}
