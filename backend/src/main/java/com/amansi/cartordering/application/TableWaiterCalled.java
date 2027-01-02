package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableCallReason;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record TableWaiterCalled(UUID businessId, UUID visitId, int tableNumber, TableCallReason reason) {
}
