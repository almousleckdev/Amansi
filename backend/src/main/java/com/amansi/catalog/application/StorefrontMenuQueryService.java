package com.amansi.catalog.application;

import com.amansi.catalog.domain.PublicMenuReader;
import com.amansi.catalog.domain.PublicMenuSnapshot;
import com.amansi.catalog.domain.PublicProductPreviewSnapshot;
import com.amansi.catalog.domain.PublicProductSnapshot;
import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.platformadmin.application.CategoryRef;
import com.amansi.platformadmin.application.ProductCategoryService;
import com.amansi.sharedkernel.TenantId;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@NamedInterface
@Service
public class StorefrontMenuQueryService {

    private static final int PREVIEWS_PER_BUSINESS = 3;

    private final PublicMenuReader reader;
    private final ProductCategoryService productCategoryService;

    public StorefrontMenuQueryService(PublicMenuReader reader, ProductCategoryService productCategoryService) {
        this.reader = reader;
        this.productCategoryService = productCategoryService;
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

    @Transactional(readOnly = true)
    @StorefrontRead
    public Map<UUID, List<PublicProductPreview>> previewsOf(Collection<UUID> businessIds) {
        return reader.readPreviews(businessIds, PREVIEWS_PER_BUSINESS).stream()
            .collect(Collectors.groupingBy(
                PublicProductPreviewSnapshot::businessId,
                Collectors.mapping(StorefrontMenuQueryService::previewOf, Collectors.toList())));
    }

    private static PublicProductPreview previewOf(PublicProductPreviewSnapshot product) {
        return new PublicProductPreview(product.id(), product.name(), product.price(), product.imageUrl());
    }

    private Map<UUID, String> categoryNamesOf(PublicMenuSnapshot snapshot) {
        var categoryIds = Stream.concat(
                        snapshot.menuGroups().stream().flatMap(group -> group.products().stream()),
                        snapshot.uncategorized().stream())
                .map(PublicProductSnapshot::categoryId)
                .collect(Collectors.toSet());
        return productCategoryService.refsOf(categoryIds).stream()
                .collect(Collectors.toMap(CategoryRef::id, CategoryRef::name));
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
}
