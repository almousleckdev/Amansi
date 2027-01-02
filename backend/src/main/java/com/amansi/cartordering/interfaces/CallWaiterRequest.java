package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.TableCallReason;
import jakarta.validation.constraints.NotNull;

public record CallWaiterRequest(@NotNull TableCallReason reason) {
}
