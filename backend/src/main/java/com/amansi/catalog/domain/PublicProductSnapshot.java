package com.amansi.catalog.domain;

import com.amansi.sharedkernel.Money;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record PublicProductSnapshot(
    UUID id, String name, @Nullable String description, Money price, UUID categoryId,
    List<String> imageUrls, List<PublicOptionGroupSnapshot> optionGroups) {
}
