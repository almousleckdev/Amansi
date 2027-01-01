package com.amansi.catalog.domain;

import java.time.Duration;
import java.time.Instant;
import com.amansi.sharedkernel.Money;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record PublicProductSnapshot(
    UUID id, String name, @Nullable String description, Money price, UUID categoryId,
    List<String> imageUrls, List<PublicOptionGroupSnapshot> optionGroups, Instant publishedAt) {

    private static final Duration NEW_FOR = Duration.ofDays(14);

    public boolean isNewAt(Instant moment) {
        return publishedAt.isAfter(moment.minus(NEW_FOR));
    }
}
