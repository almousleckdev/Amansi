package com.amansi.vendormanagement.application;

import java.util.stream.Collectors;
import java.util.Map;
import com.amansi.platformadmin.application.CategoryRef;
import com.amansi.vendormanagement.domain.NewRestaurantPolicy;
import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.platformadmin.application.CategoryQueryService;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.DeliveryAreaPolicy;
import com.amansi.vendormanagement.domain.LocationAvailability;
import com.amansi.vendormanagement.domain.NearbyPolicy;
import com.amansi.vendormanagement.domain.OpeningHours;
import com.amansi.vendormanagement.domain.OperatingZone;
import com.amansi.vendormanagement.domain.OrderingEligibility;
import com.amansi.vendormanagement.domain.PublicLocationReader;
import com.amansi.vendormanagement.domain.PublicLocationSnapshot;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class StorefrontLocationQueryService {

    private final PublicLocationReader reader;
    private final Clock clock;
    private final DeliveryAreaPolicy deliveryAreaPolicy;
    private final NearbyPolicy nearbyPolicy;
    private final SubscriptionService subscriptions;
    private final CategoryQueryService categories;
    private final BookableLocations bookable;

    public StorefrontLocationQueryService(
            PublicLocationReader reader, Clock clock, DeliveryAreaPolicy deliveryAreaPolicy,
            NearbyPolicy nearbyPolicy, SubscriptionService subscriptions, CategoryQueryService categories,
            BookableLocations bookable) {
        this.bookable = bookable;
        this.categories = categories;
        this.subscriptions = subscriptions;
        this.reader = reader;
        this.clock = clock;
        this.deliveryAreaPolicy = deliveryAreaPolicy;
        this.nearbyPolicy = nearbyPolicy;
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Page<PublicLocation> list(@Nullable GeoPoint pin, PageRequest pageRequest) {
        return list(pin, pageRequest, null);
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Page<PublicLocation> list(@Nullable GeoPoint pin, PageRequest pageRequest, @Nullable UUID categoryId) {
        var now = clock.instant();
        var categoryIds = categoryId == null ? null : categories.activeSubtreeIdsOf(categoryId);
        var page = reader.findPage(pin, nearbyPolicy.radiusMeters(), pageRequest, categoryIds);
        return new Page<>(viewsOf(page.items(), now), page.page(), page.size(), page.total());
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Optional<PublicLocation> find(UUID locationId, @Nullable GeoPoint pin) {
        var now = clock.instant();
        return reader.findById(locationId, pin).map(snapshot -> viewsOf(List.of(snapshot), now).getFirst());
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public List<PublicLocation> findOfBusinesses(Collection<UUID> businessIds, @Nullable GeoPoint pin) {
        return viewsOf(reader.findOfBusinesses(businessIds, pin), clock.instant());
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public List<PublicLocation> newNear(GeoPoint pin, int limit) {
        var now = clock.instant();
        return viewsOf(reader.findApprovedAfter(pin, nearbyPolicy.radiusMeters(), NewRestaurantPolicy.approvedAfter(now), limit), now);
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Map<UUID, List<CategoryRef>> categoriesOf(Collection<UUID> businessIds) {
        var idsByBusiness = reader.categoryIdsOf(businessIds);
        var refs = categories.refsOf(idsByBusiness.values().stream().flatMap(List::stream).collect(Collectors.toSet())).stream()
            .collect(Collectors.toMap(CategoryRef::id, ref -> ref));
        return idsByBusiness.entrySet().stream().collect(Collectors.toMap(
            Map.Entry::getKey, entry -> entry.getValue().stream().filter(refs::containsKey).map(refs::get).toList()));
    }

    private List<PublicLocation> viewsOf(List<PublicLocationSnapshot> snapshots, Instant now) {
        var lapsed = subscriptions.lapsedAmong(snapshots.stream().map(PublicLocationSnapshot::businessId).distinct().toList());
        var bookableById = bookable.of(snapshots);
        return snapshots.stream()
            .map(snapshot -> viewOf(
                snapshot, now, lapsed.contains(snapshot.businessId()), bookableById.get(snapshot.id()).takesBookings()))
            .toList();
    }

    private PublicLocation viewOf(PublicLocationSnapshot snapshot, Instant now, boolean subscriptionLapsed, boolean takesBookings) {
        var hours = snapshot.openingHours();
        var availability = LocationAvailability.of(snapshot.status(), hours, now, OperatingZone.MALI);
        var distance = snapshot.distanceMeters();
        var distanceToEnforce = deliveryAreaPolicy.enforced() ? distance : null;
        var businessStatus = subscriptionLapsed ? BusinessStatus.SUSPENDED : snapshot.businessStatus();
        var blockedBy = OrderingEligibility.blockedBy(
            businessStatus, availability, nearbyPolicy.radiusMeters(), distanceToEnforce);
        var nextOpensAt = availability == LocationAvailability.OPEN || hours == null
            ? null
            : hours.nextOpeningAfter(now, OperatingZone.MALI);
        return new PublicLocation(
            snapshot.id(), snapshot.businessId(), snapshot.name(), snapshot.address(), snapshot.city(),
            snapshot.province(), snapshot.latitude(), snapshot.longitude(), snapshot.businessDisplayName(),
            snapshot.businessPhoneNumber(), snapshot.businessLogoUrl(), snapshot.businessCoverImageUrl(),
            snapshot.businessType(), dayHoursOf(hours), takesBookings, availability.name(), nextOpensAt, distance,
            distance == null ? null : isDeliverable(distance),
            blockedBy == null, blockedBy == null ? null : blockedBy.name(),
            NewRestaurantPolicy.newSince(snapshot.approvedAt(), now));
    }

    private static List<DayHours> dayHoursOf(@Nullable OpeningHours hours) {
        return hours == null
            ? List.of()
            : hours.days().stream()
                .map(schedule -> new DayHours(schedule.day(), schedule.opensAt(), schedule.closesAt()))
                .toList();
    }

    private boolean isDeliverable(double distance) {
        return !deliveryAreaPolicy.enforced()
            || OrderingEligibility.isDeliverable(nearbyPolicy.radiusMeters(), distance);
    }

}
