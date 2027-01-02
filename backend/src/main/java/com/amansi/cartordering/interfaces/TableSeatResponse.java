package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableSeat;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record TableSeatResponse(String state, @Nullable UUID visitId, @Nullable TableJoinRequestResponse request) {

    static TableSeatResponse from(TableSeat seat) {
        var request = seat.request();
        return new TableSeatResponse(
            seat.state().name(), seat.visitId(), request == null ? null : TableJoinRequestResponse.from(request));
    }
}
