package com.amansi.promotions.application;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record LiveCampaign(UUID id, String headline, UUID feastId, Instant until) {
}
