package com.amansi.vendormanagement.application;

import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.domain.DeliveryAreaPolicy;
import com.amansi.vendormanagement.domain.LocationAvailability;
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
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class StorefrontLocationQueryService {

    private final PublicLocationReader reader;
    private final Clock clock;
    private final DeliveryAreaPolicy deliveryAreaPolicy;

    public StorefrontLocationQueryService(
            PublicLocationReader reader, Clock clock, DeliveryAreaPolicy deliveryAreaPolicy) {
        this.reader = reader;
        this.clock = clock;
        this.deliveryAreaPolicy = deliveryAreaPolicy;
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Page<PublicLocation> list(@Nullable GeoPoint pin, PageRequest pageRequest) {
        var now = clock.instant();
        return reader.findPage(pin, pageRequest).map(snapshot -> viewOf(snapshot, now));
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Optional<PublicLocation> find(UUID locationId, @Nullable GeoPoint pin) {
        var now = clock.instant();
        return reader.findById(locationId, pin).map(snapshot -> viewOf(snapshot, now));
    }

    private PublicLocation viewOf(PublicLocationSnapshot snapshot, Instant now) {
        var hours = snapshot.openingHours();
        var availability = LocationAvailability.of(snapshot.status(), hours, now, OperatingZone.MALI);
        var distance = snapshot.distanceMeters();
        var distanceToEnforce = deliveryAreaPolicy.enforced() ? distance : null;
        var blockedBy = OrderingEligibility.blockedBy(
            snapshot.businessStatus(), availability, snapshot.deliveryRadiusMeters(), distanceToEnforce);
        var nextOpensAt = availability == LocationAvailability.OPEN || hours == null
            ? null
            : hours.nextOpeningAfter(now, OperatingZone.MALI);
        return new PublicLocation(
            snapshot.id(), snapshot.businessId(), snapshot.name(), snapshot.address(), snapshot.city(),
            snapshot.province(), snapshot.businessDisplayName(), snapshot.businessLogoUrl(), snapshot.businessCoverImageUrl(),
            snapshot.businessType(), snapshot.bookingCapacityPerSlot() > 0, availability.name(), nextOpensAt, distance,
            distance == null ? null : isDeliverable(snapshot, distance),
            blockedBy == null, blockedBy == null ? null : blockedBy.name());
    }

    private boolean isDeliverable(PublicLocationSnapshot snapshot, double distance) {
        return !deliveryAreaPolicy.enforced()
            || OrderingEligibility.isDeliverable(snapshot.deliveryRadiusMeters(), distance);
    }

    public record PublicLocation(
        UUID id,
        UUID businessId,
        String name,
        String address,
        String city,
        String province,
        String businessDisplayName,
        @Nullable String businessLogoUrl,
        @Nullable String businessCoverImageUrl,
        BusinessType businessType,
        boolean acceptsBookings,
        String availability,
        @Nullable Instant nextOpensAt,
        @Nullable Double distanceMeters,
        @Nullable Boolean deliverable,
        boolean canOrder,
        @Nullable String cannotOrderReason) {
    }
}
