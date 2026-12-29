package com.amansi.deliverydispatch.application;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;

@NamedInterface
public record ArrivalWindow(Instant earliest, Instant latest) {
}
