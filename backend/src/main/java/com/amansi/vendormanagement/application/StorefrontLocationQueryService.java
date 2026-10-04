package com.amansi.vendormanagement.application;

import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.domain.DeliveryAreaPolicy;
import com.amansi.vendormanagement.domain.LocationAvailability;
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
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalTime;
import java.util.List;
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
            snapshot.province(), snapshot.latitude(), snapshot.longitude(), snapshot.businessDisplayName(),
            snapshot.businessPhoneNumber(), snapshot.businessLogoUrl(), snapshot.businessCoverImageUrl(),
            snapshot.businessType(), dayHoursOf(hours), snapshot.bookingCapacityPerSlot() > 0, availability.name(), nextOpensAt, distance,
            distance == null ? null : isDeliverable(snapshot, distance),
            blockedBy == null, blockedBy == null ? null : blockedBy.name());
    }

    private static List<DayHours> dayHoursOf(@Nullable OpeningHours hours) {
        return hours == null
            ? List.of()
            : hours.days().stream()
                .map(schedule -> new DayHours(schedule.day(), schedule.opensAt(), schedule.closesAt()))
                .toList();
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
        double latitude,
        double longitude,
        String businessDisplayName,
        String businessPhoneNumber,
        @Nullable String businessLogoUrl,
        @Nullable String businessCoverImageUrl,
        BusinessType businessType,
        List<DayHours> openingHours,
        boolean acceptsBookings,
        String availability,
        @Nullable Instant nextOpensAt,
        @Nullable Double distanceMeters,
        @Nullable Boolean deliverable,
        boolean canOrder,
        @Nullable String cannotOrderReason) {
    }

    public record DayHours(DayOfWeek day, LocalTime opensAt, LocalTime closesAt) {
    }
}
