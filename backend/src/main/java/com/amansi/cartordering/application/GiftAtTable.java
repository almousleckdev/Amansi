package com.amansi.cartordering.application;

import com.amansi.loyalty.application.ReadyGift;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record GiftAtTable(ReadyGift gift, UUID personId, @Nullable String customerName) {
}
