package com.amansi.promotions.application;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record IssuedPersonalCoupon(UUID couponId, String code, Instant validUntil) {
}
