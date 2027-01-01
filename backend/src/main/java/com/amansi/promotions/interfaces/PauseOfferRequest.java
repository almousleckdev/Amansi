package com.amansi.promotions.interfaces;

import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

public record PauseOfferRequest(@Nullable @Size(max = 500) String reason) {
}
