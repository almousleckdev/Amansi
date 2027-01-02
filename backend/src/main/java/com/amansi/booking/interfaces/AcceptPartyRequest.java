package com.amansi.booking.interfaces;

import jakarta.validation.constraints.NotNull;

import java.util.UUID;

public record AcceptPartyRequest(@NotNull UUID proposalId) {
}
