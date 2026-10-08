package com.amansi.chat.interfaces;

import jakarta.validation.constraints.NotNull;

import java.util.UUID;

public record OpenRestaurantConversationRequest(@NotNull UUID businessId) {
}
