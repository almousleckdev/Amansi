package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

public record ProductSpec(UUID productId, Money basePrice, List<OptionGroupSpec> optionGroups) {

    public ProductSpec {
        optionGroups = List.copyOf(optionGroups);
    }

    public record OptionGroupSpec(UUID id, boolean required, int minSelections, int maxSelections, List<OptionSpec> options) {

        public OptionGroupSpec {
            options = List.copyOf(options);
        }
    }

    public record OptionSpec(UUID id, Money priceDelta) {
    }

    public Money unitPriceFor(Set<UUID> chosenOptionIds) {
        var knownOptionIds = optionGroups.stream()
            .flatMap(group -> group.options().stream())
            .map(OptionSpec::id)
            .collect(Collectors.toSet());
        if (!knownOptionIds.containsAll(chosenOptionIds)) {
            throw new IllegalArgumentException("an option does not belong to the product");
        }
        var price = basePrice;
        for (var group : optionGroups) {
            var chosen = group.options().stream().filter(option -> chosenOptionIds.contains(option.id())).toList();
            var minimum = group.required() ? Math.max(1, group.minSelections()) : group.minSelections();
            if (chosen.size() < minimum) {
                throw new IllegalArgumentException("an option group requires at least " + minimum + " selection(s)");
            }
            if (chosen.size() > group.maxSelections()) {
                throw new IllegalArgumentException("an option group allows at most " + group.maxSelections() + " selection(s)");
            }
            for (var option : chosen) {
                price = price.add(option.priceDelta());
            }
        }
        return price;
    }
}
