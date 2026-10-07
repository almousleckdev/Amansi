package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.ArrivalWindow;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record ArrivalWindowResponse(Instant earliest, Instant latest) {

    static @Nullable ArrivalWindowResponse from(@Nullable ArrivalWindow window) {
        return window == null ? null : new ArrivalWindowResponse(window.earliest(), window.latest());
    }
}
