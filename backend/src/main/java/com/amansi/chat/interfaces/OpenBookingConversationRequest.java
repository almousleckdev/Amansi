package com.amansi.chat.interfaces;

import jakarta.validation.constraints.NotNull;

import java.util.UUID;

public record OpenBookingConversationRequest(@NotNull UUID bookingId) {
}
