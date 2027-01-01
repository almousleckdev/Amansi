package com.amansi.catalog.application;

import org.springframework.modulith.NamedInterface;

import java.util.List;
import java.util.Set;
import java.util.UUID;

@NamedInterface
public record DishPrices(List<DishPrice> dishes, Set<UUID> groupIds) {
}
