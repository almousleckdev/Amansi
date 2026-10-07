package com.amansi.cartordering.interfaces;

import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record OrderLocationResponse(
    UUID id, String name, @Nullable Double latitude, @Nullable Double longitude, @Nullable String phoneNumber) {
}
