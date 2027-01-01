package com.amansi.promotions.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record RunningPromotion(UUID id, UUID businessId, String name) {
}
