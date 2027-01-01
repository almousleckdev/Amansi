package com.amansi.storefront.application;

import org.springframework.modulith.NamedInterface;

import java.util.Set;
import java.util.UUID;

@NamedInterface
public interface SavedRestaurants {

    Set<UUID> of(UUID customerId);
}
