package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.CashCollection;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record CashCollectionResponse(
    UUID id, CartPriceResponse amount, @Nullable CartPriceResponse tendered, @Nullable CartPriceResponse change,
    Instant collectedAt, UUID collectedBy, @Nullable Instant reversedAt, @Nullable String reversalReason) {

    static CashCollectionResponse from(CashCollection collection) {
        var reversal = collection.reversal();
        return new CashCollectionResponse(
            collection.id(), CartPriceResponse.from(collection.amount()), CartPriceResponse.from(collection.tendered()),
            CartPriceResponse.from(collection.change()), collection.collectedAt(), collection.collectedBy(),
            reversal == null ? null : reversal.reversedAt(), reversal == null ? null : reversal.reason());
    }
}
