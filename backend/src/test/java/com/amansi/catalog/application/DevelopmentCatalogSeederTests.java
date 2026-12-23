package com.amansi.catalog.application;

import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platformadmin.application.ProductCategoryService;
import com.amansi.platformadmin.domain.CategoryStatus;
import com.amansi.platformadmin.domain.ProductCategory;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.application.DevelopmentBusinessSeeder;
import com.amansi.vendormanagement.application.SampleBusinessSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class DevelopmentCatalogSeederTests {

    private static final Instant NOW = Instant.parse("2026-12-01T10:00:00Z");
    private static final List<String> PRODUCT_CATEGORY_NAMES = List.of(
        "Starters", "Main Dishes", "Sides", "Salads", "Sandwiches & Burgers", "Pizza", "Grills", "Desserts",
        "Beverages");

    @AfterEach
    void clearTenantContext() {
        TenantContext.clear();
    }

    private static ProductCategoryService productCategories() {
        var service = mock(ProductCategoryService.class);
        var categories = PRODUCT_CATEGORY_NAMES.stream()
            .map(name -> ProductCategory.reconstitute(UUID.randomUUID(), name, 0, CategoryStatus.ACTIVE, NOW, null))
            .toList();
        when(service.listActive()).thenReturn(categories);
        return service;
    }

    @Test
    void createsEveryNewRestaurantsBusinessLocationAndMenuUnderItsOwnTenantContext() {
        var seenTenantIdsDuringOpenLocation = new ArrayList<TenantId>();
        var seenTenantIdsDuringMenuSeeding = new ArrayList<TenantId>();

        var businessSeeder = mock(DevelopmentBusinessSeeder.class);
        when(businessSeeder.findExistingBusinessId(any(SampleBusinessSeed.class))).thenReturn(Optional.empty());
        when(businessSeeder.createBusiness(any(SampleBusinessSeed.class))).thenAnswer(invocation -> TenantId.generate());
        org.mockito.Mockito.doAnswer(invocation -> {
            seenTenantIdsDuringOpenLocation.add(TenantContext.current().orElseThrow());
            return null;
        }).when(businessSeeder).openLocation(any(TenantId.class), any(SampleBusinessSeed.class));

        var menuSeeder = mock(DevelopmentMenuSeeder.class);
        org.mockito.Mockito.doAnswer(invocation -> {
            seenTenantIdsDuringMenuSeeding.add(TenantContext.current().orElseThrow());
            return null;
        }).when(menuSeeder).seed(any(TenantId.class), any(), any());

        var seededCount = new DevelopmentCatalogSeeder(businessSeeder, menuSeeder, productCategories()).seedMissing();

        var sampleRestaurants = DevelopmentRestaurantSamples.all();
        assertThat(seededCount).isEqualTo(sampleRestaurants.size());
        assertThat(seededCount).isGreaterThanOrEqualTo(10);
        assertThat(seenTenantIdsDuringOpenLocation).hasSize(sampleRestaurants.size());
        assertThat(seenTenantIdsDuringMenuSeeding).isEqualTo(seenTenantIdsDuringOpenLocation);
        assertThat(TenantContext.current()).isEmpty();
    }

    @Test
    void skipsARestaurantWhoseBusinessAlreadyExists() {
        var businessSeeder = mock(DevelopmentBusinessSeeder.class);
        when(businessSeeder.findExistingBusinessId(any(SampleBusinessSeed.class)))
            .thenReturn(Optional.of(TenantId.generate()));
        var menuSeeder = mock(DevelopmentMenuSeeder.class);

        var seededCount = new DevelopmentCatalogSeeder(businessSeeder, menuSeeder, productCategories()).seedMissing();

        assertThat(seededCount).isZero();
        verify(businessSeeder, never()).createBusiness(any());
        verify(businessSeeder, never()).openLocation(any(), any());
        verify(menuSeeder, never()).seed(any(), any(), any());
    }

    @Test
    void passesTheResolvedProductCategoryIdsToTheMenuSeederForEveryRestaurant() {
        var businessSeeder = mock(DevelopmentBusinessSeeder.class);
        when(businessSeeder.findExistingBusinessId(any(SampleBusinessSeed.class))).thenReturn(Optional.empty());
        when(businessSeeder.createBusiness(any(SampleBusinessSeed.class))).thenAnswer(invocation -> TenantId.generate());
        var menuSeeder = mock(DevelopmentMenuSeeder.class);
        var productCategories = productCategories();

        new DevelopmentCatalogSeeder(businessSeeder, menuSeeder, productCategories).seedMissing();

        var expectedCategoryNames = productCategories.listActive().stream().map(ProductCategory::name).toList();
        verify(menuSeeder, org.mockito.Mockito.atLeastOnce()).seed(
            any(TenantId.class), any(),
            org.mockito.Mockito.argThat(map -> expectedCategoryNames.containsAll(map.keySet())));
    }
}
