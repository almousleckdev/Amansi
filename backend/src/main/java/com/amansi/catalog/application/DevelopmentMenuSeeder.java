package com.amansi.catalog.application;

import com.amansi.catalog.domain.MenuGroup;
import com.amansi.catalog.domain.MenuGroupRepository;
import com.amansi.catalog.domain.Option;
import com.amansi.catalog.domain.OptionGroup;
import com.amansi.catalog.domain.Product;
import com.amansi.catalog.domain.ProductRepository;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
class DevelopmentMenuSeeder {

    private static final String SIZE_OPTION_GROUP_NAME = "Taille";

    private final MenuGroupRepository menuGroups;
    private final ProductRepository products;
    private final Clock clock;

    DevelopmentMenuSeeder(MenuGroupRepository menuGroups, ProductRepository products, Clock clock) {
        this.menuGroups = menuGroups;
        this.products = products;
        this.clock = clock;
    }

    @Transactional
    @TenantScoped
    void seed(TenantId businessId, List<SampleMenuGroupSeed> menuGroupSeeds, Map<String, UUID> categoryIdsByName) {
        var now = clock.instant();
        for (var groupSeed : menuGroupSeeds) {
            var menuGroup = MenuGroup.create(businessId, groupSeed.name(), 0, now);
            for (var itemSeed : groupSeed.items()) {
                var product = createProduct(businessId, itemSeed, categoryIdsByName, now);
                products.save(product);
                menuGroup.addProduct(product.id());
            }
            menuGroups.save(menuGroup);
        }
    }

    private Product createProduct(
            TenantId businessId, SampleMenuItemSeed itemSeed, Map<String, UUID> categoryIdsByName, Instant now) {
        var categoryId = categoryIdsByName.get(itemSeed.productCategoryName());
        if (categoryId == null) {
            throw new IllegalStateException("unknown product category: " + itemSeed.productCategoryName());
        }
        var product = Product.create(
            businessId, categoryId, itemSeed.name(), itemSeed.description(),
            Money.of(itemSeed.priceMinorUnits(), CurrencyCode.XOF), now);
        itemSeed.imageUrls().forEach(product::addImage);
        if (!itemSeed.sizeOptions().isEmpty()) {
            product.addOptionGroup(sizeOptionGroup(itemSeed.sizeOptions()));
        }
        return product;
    }

    private OptionGroup sizeOptionGroup(List<SampleSizeOption> sizeOptions) {
        var group = OptionGroup.create(SIZE_OPTION_GROUP_NAME, true, 1, 1, 0);
        for (var i = 0; i < sizeOptions.size(); i++) {
            var option = sizeOptions.get(i);
            group.addOption(Option.create(option.name(), Money.of(option.priceDeltaMinorUnits(), CurrencyCode.XOF), i));
        }
        return group;
    }
}
