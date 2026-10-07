package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.DriverPresenceView;
import org.jspecify.annotations.Nullable;

public record PresenceResponse(String availability, boolean reachable, @Nullable PositionResponse position) {

    static PresenceResponse from(DriverPresenceView view) {
        return new PresenceResponse(
            view.availability().name(), view.reachable(), PositionResponse.from(view.position()));
    }
}
