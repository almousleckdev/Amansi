package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableJoinRequest;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record TableSeat(TableSeatState state, @Nullable UUID visitId, @Nullable TableJoinRequest request) {

    static final TableSeat FREE = new TableSeat(TableSeatState.FREE, null, null);
}
