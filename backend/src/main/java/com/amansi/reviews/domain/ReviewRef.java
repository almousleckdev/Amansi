package com.amansi.reviews.domain;

import java.util.UUID;

public record ReviewRef(UUID id, UUID businessId, UUID customerId, boolean hidden) {
}
