package com.amansi.vendormanagement.application;

import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.platformadmin.application.CategoryQueryService;
import com.amansi.platformadmin.domain.Category;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.Location;
import com.amansi.vendormanagement.domain.LocationRepository;
import com.amansi.vendormanagement.domain.OpeningHours;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class DevelopmentBusinessSeeder {

    private static final int DEFAULT_DELIVERY_RADIUS_METERS = 4000;
    private static final LocalTime OPENS_AT = LocalTime.of(8, 0);
    private static final LocalTime CLOSES_AT = LocalTime.of(22, 0);

    private final BusinessRepository businesses;
    private final LocationRepository locations;
    private final CategoryQueryService categories;
    private final Clock clock;

    public DevelopmentBusinessSeeder(
            BusinessRepository businesses, LocationRepository locations, CategoryQueryService categories,
            Clock clock) {
        this.businesses = businesses;
        this.locations = locations;
        this.categories = categories;
        this.clock = clock;
    }

    public Optional<TenantId> findExistingBusinessId(SampleBusinessSeed seed) {
        return businesses.findAll().stream()
            .filter(business -> business.legalName().equals(seed.legalName()))
            .map(Business::id)
            .findFirst();
    }

    public TenantId createBusiness(SampleBusinessSeed seed) {
        var now = clock.instant();
        var business = Business.registerPendingReview(
            seed.legalName(), seed.displayName(), PhoneNumber.of(seed.phoneNumber()), Email.of(seed.email()),
            seed.businessType(), now);
        business.approve(now);
        business.attachLogo(seed.logoUrl(), now);
        business.attachCoverImage(seed.coverImageUrl(), now);
        businesses.save(business);

        resolveCategoryId(seed.primaryCuisineCategorySlug())
            .ifPresent(categoryId -> businesses.saveCategories(business.id(), categoryId, List.of()));

        return business.id();
    }

    @Transactional
    @TenantScoped
    public void openLocation(TenantId businessId, SampleBusinessSeed seed) {
        var now = clock.instant();
        var location = Location.create(
            businessId, seed.displayName(), seed.address(), seed.city(), seed.province(),
            GeoPoint.of(seed.latitude(), seed.longitude()), DEFAULT_DELIVERY_RADIUS_METERS,
            OpeningHours.everyDay(OPENS_AT, CLOSES_AT), now);
        location.open(now, true);
        locations.save(location);
    }

    private Optional<UUID> resolveCategoryId(String slug) {
        return categories.activeTopLevel().stream()
            .filter(category -> category.slug().value().equals(slug))
            .map(Category::id)
            .findFirst();
    }
}
