package com.amansi.catalog.application;

import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platformadmin.application.ProductCategoryService;
import com.amansi.platformadmin.domain.ProductCategory;
import com.amansi.vendormanagement.application.DevelopmentBusinessSeeder;
import org.springframework.stereotype.Service;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class DevelopmentCatalogSeeder {

    private final DevelopmentBusinessSeeder businessSeeder;
    private final DevelopmentMenuSeeder menuSeeder;
    private final ProductCategoryService productCategories;

    public DevelopmentCatalogSeeder(
            DevelopmentBusinessSeeder businessSeeder, DevelopmentMenuSeeder menuSeeder,
            ProductCategoryService productCategories) {
        this.businessSeeder = businessSeeder;
        this.menuSeeder = menuSeeder;
        this.productCategories = productCategories;
    }

    public int seedMissing() {
        var categoryIdsByName = productCategories.listActive().stream()
            .collect(Collectors.toMap(ProductCategory::name, ProductCategory::id));

        var seededCount = 0;
        for (var restaurant : DevelopmentRestaurantSamples.all()) {
            if (businessSeeder.findExistingBusinessId(restaurant.business()).isPresent()) {
                continue;
            }
            seedRestaurant(restaurant, categoryIdsByName);
            seededCount++;
        }
        return seededCount;
    }

    private void seedRestaurant(SampleRestaurantSeed restaurant, Map<String, UUID> categoryIdsByName) {
        var businessId = businessSeeder.createBusiness(restaurant.business());
        TenantContext.set(businessId);
        try {
            businessSeeder.openLocation(businessId, restaurant.business());
            menuSeeder.seed(businessId, restaurant.menuGroups(), categoryIdsByName);
        } finally {
            TenantContext.clear();
        }
    }
}
