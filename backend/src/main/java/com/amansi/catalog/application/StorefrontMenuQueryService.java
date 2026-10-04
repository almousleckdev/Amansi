package com.amansi.catalog.application;

import com.amansi.catalog.domain.PublicMenuReader;
import com.amansi.catalog.domain.PublicMenuSnapshot;
import com.amansi.catalog.domain.PublicMenuSnapshot.PublicProductSnapshot;
import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.platformadmin.application.CategoryService;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.ProductSpec;
import com.amansi.sharedkernel.TenantId;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import java.util.HashMap;

@NamedInterface
@Service
public class StorefrontMenuQueryService {

    private final PublicMenuReader reader;
    private final CategoryService categoryService;

    public StorefrontMenuQueryService(PublicMenuReader reader, CategoryService categoryService) {
        this.reader = reader;
        this.categoryService = categoryService;
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public PublicMenu menuOf(UUID businessId) {
        var snapshot = reader.readMenu(TenantId.of(businessId));
        var categoryNames = categoryNamesOf(snapshot);
        return new PublicMenu(
            snapshot.menuGroups().stream()
                .map(group -> new PublicMenuGroup(
                    group.id(), group.name(),
                    group.products().stream().map(product -> productOf(product, categoryNames)).toList()))
                .toList(),
            snapshot.uncategorized().stream().map(product -> productOf(product, categoryNames)).toList());
    }

    private Map<UUID, String> categoryNamesOf(PublicMenuSnapshot snapshot) {
        var categoryIds = Stream.concat(
                snapshot.menuGroups().stream().flatMap(group -> group.products().stream()),
                snapshot.uncategorized().stream())
            .map(PublicProductSnapshot::categoryId)
            .collect(Collectors.toSet());
        return categoryService.refsOf(categoryIds).stream()
            .collect(Collectors.toMap(CategoryService.CategoryRef::id, CategoryService.CategoryRef::name));
    }

    private static PublicProduct productOf(PublicProductSnapshot product, Map<UUID, String> categoryNames) {
        var categoryName = Objects.requireNonNull(
            categoryNames.get(product.categoryId()), () -> "missing category " + product.categoryId());
        return new PublicProduct(
            product.id(), product.name(), product.description(), product.price(), product.categoryId(),
            categoryName, product.imageUrls(),
            product.optionGroups().stream()
                .map(group -> new PublicOptionGroup(
                    group.id(), group.name(), group.required(), group.minSelections(), group.maxSelections(),
                    group.options().stream()
                        .map(option -> new PublicOption(option.id(), option.name(), option.priceDelta()))
                        .toList()))
                .toList());
    }

    public record PublicMenu(List<PublicMenuGroup> menuGroups, List<PublicProduct> uncategorized) {

        public Map<UUID, PublicProduct> productsById() {
            var products = new HashMap<UUID, PublicProduct>();
            Stream.concat(menuGroups.stream().flatMap(group -> group.products().stream()), uncategorized.stream())
                .forEach(product -> products.put(product.id(), product));
            return products;
        }
    }

    public record PublicMenuGroup(UUID id, String name, List<PublicProduct> products) {
    }

    public record PublicProduct(
        UUID id, String name, @Nullable String description, Money price, UUID categoryId, String categoryName,
        List<String> imageUrls, List<PublicOptionGroup> optionGroups) {

        public ProductSpec spec() {
            return new ProductSpec(
                id, price,
                optionGroups.stream()
                    .map(group -> new ProductSpec.OptionGroupSpec(
                        group.id(), group.required(), group.minSelections(), group.maxSelections(),
                        group.options().stream()
                            .map(option -> new ProductSpec.OptionSpec(option.id(), option.priceDelta()))
                            .toList()))
                    .toList());
        }
    }

    public record PublicOptionGroup(
        UUID id, String name, boolean required, int minSelections, int maxSelections, List<PublicOption> options) {
    }

    public record PublicOption(UUID id, String name, Money priceDelta) {
    }
}
