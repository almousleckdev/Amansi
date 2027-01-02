package com.amansi.catalog.application;

import com.amansi.catalog.domain.MenuGroup;
import com.amansi.catalog.domain.MenuGroupRepository;
import com.amansi.catalog.domain.ProductRepository;
import com.amansi.catalog.domain.ProductStatus;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.TenantId;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;
import java.util.stream.Collectors;

@NamedInterface
@Service
public class DishPriceQueryService {

    private final ProductRepository products;
    private final MenuGroupRepository menuGroups;

    public DishPriceQueryService(ProductRepository products, MenuGroupRepository menuGroups) {
        this.products = products;
        this.menuGroups = menuGroups;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public DishPrices of(UUID businessId) {
        var tenant = TenantId.of(businessId);
        var groups = menuGroups.findByBusinessId(tenant);
        var dishes = products.findByBusinessId(tenant).stream()
            .map(product -> new DishPrice(
                product.id(), product.name(), product.basePrice().amountMinorUnits(), product.priceRaisedAt(),
                product.status() == ProductStatus.ACTIVE,
                MenuGroup.idsOfThoseWith(product.id(), groups)))
            .toList();
        return new DishPrices(dishes, groups.stream().map(MenuGroup::id).collect(Collectors.toUnmodifiableSet()));
    }
}
