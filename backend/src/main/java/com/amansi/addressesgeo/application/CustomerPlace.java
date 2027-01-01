package com.amansi.addressesgeo.application;

import com.amansi.sharedkernel.GeoPoint;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record CustomerPlace(UUID customerId, GeoPoint pin) {
}
