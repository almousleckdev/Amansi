package com.amansi.catalog.application;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record PublicMenu(List<PublicMenuGroup> menuGroups, List<PublicProduct> uncategorized) {

    public Map<UUID, PublicProduct> productsById() {
        var products = new HashMap<UUID, PublicProduct>();
        Stream.concat(menuGroups.stream().flatMap(group -> group.products().stream()), uncategorized.stream())
            .forEach(product -> products.put(product.id(), product));
        return products;
    }

    public Set<UUID> groupIdsOf(UUID productId) {
        return menuGroups.stream()
            .filter(group -> group.products().stream().anyMatch(product -> product.id().equals(productId)))
            .map(PublicMenuGroup::id)
            .collect(Collectors.toUnmodifiableSet());
    }
}
