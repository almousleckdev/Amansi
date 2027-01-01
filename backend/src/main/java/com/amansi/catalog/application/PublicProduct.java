package com.amansi.catalog.application;

import com.amansi.sharedkernel.OptionSpec;
import com.amansi.sharedkernel.OptionGroupSpec;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.ProductSpec;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record PublicProduct(
    UUID id, String name, @Nullable String description, Money price, UUID categoryId, String categoryName,
    List<String> imageUrls, List<PublicOptionGroup> optionGroups, boolean isNew) {

    public ProductSpec spec() {
        return new ProductSpec(
            id, price,
            optionGroups.stream()
                .map(group -> new OptionGroupSpec(
                    group.id(), group.required(), group.minSelections(), group.maxSelections(),
                    group.options().stream()
                        .map(option -> new OptionSpec(option.id(), option.priceDelta()))
                        .toList()))
                .toList());
    }
}
