package com.amansi.cartordering.interfaces;

import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record CartOptionResponse(UUID id, @Nullable String name) {
}
