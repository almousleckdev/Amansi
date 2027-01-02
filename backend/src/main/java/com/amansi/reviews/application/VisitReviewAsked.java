package com.amansi.reviews.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record VisitReviewAsked(UUID customerId, UUID visitId, String businessName) {
}
