package com.amansi.promotions.application;

import com.amansi.promotions.domain.OrderedDish;
import org.springframework.modulith.NamedInterface;

import java.util.List;
import java.util.UUID;

@NamedInterface
public record LocationDishes(UUID businessId, UUID locationId, List<OrderedDish> dishes) {
}
