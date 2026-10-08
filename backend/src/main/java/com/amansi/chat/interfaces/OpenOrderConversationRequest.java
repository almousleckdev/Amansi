package com.amansi.chat.interfaces;

import com.amansi.chat.domain.PartyRole;
import jakarta.validation.constraints.NotNull;

import java.util.UUID;

public record OpenOrderConversationRequest(@NotNull UUID orderId, @NotNull PartyRole with) {
}
