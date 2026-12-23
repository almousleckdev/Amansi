package com.amansi.vendormanagement.application;

import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platformadmin.application.CategoryQueryService;
import com.amansi.platformadmin.domain.Category;
import com.amansi.platformadmin.domain.CategorySlug;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.Location;
import com.amansi.vendormanagement.domain.LocationRepository;
import com.amansi.vendormanagement.domain.LocationStatus;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class DevelopmentBusinessSeederTests {

    private static final Instant NOW = Instant.parse("2026-12-01T10:00:00Z");

    private static final class InMemoryBusinesses implements BusinessRepository {
        final List<Business> saved = new ArrayList<>();
        final Map<TenantId, List<UUID>> categoryIds = new HashMap<>();

        @Override
        public Optional<Business> findById(TenantId id) {
            return saved.stream().filter(business -> business.id().equals(id)).findFirst();
        }

        @Override
        public List<Business> findAll() {
            return List.copyOf(saved);
        }

        @Override
        public void save(Business business) {
            saved.removeIf(existing -> existing.id().equals(business.id()));
            saved.add(business);
        }

        @Override
        public void saveCategories(TenantId businessId, UUID primaryCategoryId, List<UUID> additionalCategoryIds) {
            var all = new ArrayList<UUID>();
            all.add(primaryCategoryId);
            all.addAll(additionalCategoryIds);
            categoryIds.put(businessId, all);
        }

        @Override
        public List<UUID> findCategoryIds(TenantId businessId) {
            return categoryIds.getOrDefault(businessId, List.of());
        }
    }

    private static final class InMemoryLocations implements LocationRepository {
        final List<Location> saved = new ArrayList<>();

        @Override
        public Optional<Location> findById(UUID id) {
            return saved.stream().filter(location -> location.id().equals(id)).findFirst();
        }

        @Override
        public List<Location> findByBusinessId(TenantId businessId) {
            return saved.stream().filter(location -> location.businessId().equals(businessId)).toList();
        }

        @Override
        public void save(Location location) {
            saved.removeIf(existing -> existing.id().equals(location.id()));
            saved.add(location);
        }
    }

    @AfterEach
    void clearTenantContext() {
        TenantContext.clear();
    }

    private static SampleBusinessSeed sample(String legalName) {
        return new SampleBusinessSeed(
            legalName, "Le Teranga Bamako", "+22370010001", "contact@teranga-bamako.ml", BusinessType.RESTAURANT,
            "https://picsum.photos/seed/logo/400/400", "https://picsum.photos/seed/cover/1200/600",
            "Avenue de l'OUA, Hippodrome", "Bamako", "Bamako Capital District", 12.6452, -7.9978, "food-and-dining");
    }

    private static CategoryQueryService categoriesWith(String slug, UUID categoryId) {
        var category = Category.reconstitute(
            categoryId, null, "Food & Dining", new CategorySlug(slug), null, null, null, 0,
            com.amansi.platformadmin.domain.CategoryStatus.ACTIVE, NOW, NOW, java.util.Set.of());
        var categories = mock(CategoryQueryService.class);
        when(categories.activeTopLevel()).thenReturn(List.of(category));
        return categories;
    }

    private static DevelopmentBusinessSeeder seeder(
            InMemoryBusinesses businesses, InMemoryLocations locations, CategoryQueryService categories) {
        return new DevelopmentBusinessSeeder(businesses, locations, categories, Clock.fixed(NOW, ZoneOffset.UTC));
    }

    @Test
    void createBusinessRegistersAnApprovedBusinessAndAssignsItsCuisineCategory() {
        var categoryId = UUID.randomUUID();
        var businesses = new InMemoryBusinesses();
        var locations = new InMemoryLocations();

        var businessId = seeder(businesses, locations, categoriesWith("food-and-dining", categoryId))
            .createBusiness(sample("Le Teranga Bamako SARL"));

        assertThat(businesses.saved).hasSize(1);
        var business = businesses.saved.get(0);
        assertThat(business.id()).isEqualTo(businessId);
        assertThat(business.status()).isEqualTo(BusinessStatus.ACTIVE);
        assertThat(business.logoUrl()).isNotBlank();
        assertThat(business.coverImageUrl()).isNotBlank();
        assertThat(businesses.categoryIds.get(businessId)).containsExactly(categoryId);
    }

    @Test
    void openLocationCreatesAnOpenLocationForTheBusiness() {
        var businesses = new InMemoryBusinesses();
        var locations = new InMemoryLocations();
        var theSeeder = seeder(businesses, locations, categoriesWith("food-and-dining", UUID.randomUUID()));
        var seed = sample("Le Teranga Bamako SARL");
        var businessId = theSeeder.createBusiness(seed);

        TenantContext.set(businessId);
        theSeeder.openLocation(businessId, seed);

        assertThat(locations.saved).hasSize(1);
        var location = locations.saved.get(0);
        assertThat(location.businessId()).isEqualTo(businessId);
        assertThat(location.status()).isEqualTo(LocationStatus.OPEN);
    }

    @Test
    void findExistingBusinessIdIsEmptyUntilTheLegalNameHasBeenSeeded() {
        var businesses = new InMemoryBusinesses();
        var locations = new InMemoryLocations();
        var theSeeder = seeder(businesses, locations, categoriesWith("food-and-dining", UUID.randomUUID()));
        var seed = sample("Le Teranga Bamako SARL");

        assertThat(theSeeder.findExistingBusinessId(seed)).isEmpty();

        var businessId = theSeeder.createBusiness(seed);

        assertThat(theSeeder.findExistingBusinessId(seed)).contains(businessId);
    }

    @Test
    void aCuisineCategoryThatDoesNotExistIsSkippedWithoutFailingTheSeed() {
        var businesses = new InMemoryBusinesses();
        var locations = new InMemoryLocations();
        var categories = categoriesWith("coffee-and-tea", UUID.randomUUID());

        var businessId = seeder(businesses, locations, categories).createBusiness(sample("Le Teranga Bamako SARL"));

        assertThat(businesses.categoryIds).isEmpty();
        assertThat(businessId).isNotNull();
    }
}
