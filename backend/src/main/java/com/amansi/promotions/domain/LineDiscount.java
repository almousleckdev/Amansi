package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record LineDiscount(int line, UUID promotionId, long amount) {
}
