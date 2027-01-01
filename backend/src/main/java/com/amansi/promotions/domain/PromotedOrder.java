package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public record PromotedOrder(long foodSubtotal, boolean firstAtRestaurant) {
}
