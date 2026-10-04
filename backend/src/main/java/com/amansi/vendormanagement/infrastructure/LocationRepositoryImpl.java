package com.amansi.vendormanagement.infrastructure;

import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.Location;
import com.amansi.vendormanagement.domain.LocationRepository;
import com.amansi.vendormanagement.domain.DaySchedule;
import com.amansi.vendormanagement.domain.LocationStatus;
import com.amansi.vendormanagement.domain.OpeningHours;
import org.springframework.stereotype.Repository;

import java.time.DayOfWeek;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class LocationRepositoryImpl implements LocationRepository {

    private final LocationJpaRepository jpaRepository;

    LocationRepositoryImpl(LocationJpaRepository jpaRepository) {
        this.jpaRepository = jpaRepository;
    }

    @Override
    public Optional<Location> findById(UUID id) {
        return jpaRepository.findById(id).map(this::toDomain);
    }

    @Override
    public List<Location> findByBusinessId(TenantId businessId) {
        return jpaRepository.findByBusinessId(businessId.value()).stream().map(this::toDomain).toList();
    }

    @Override
    public void save(Location location) {
        var existingOpt = jpaRepository.findById(location.id());
        LocationJpaEntity entity;
        if (existingOpt.isPresent()) {
            entity = existingOpt.get();
            entity.setStatus(location.status().name());
            entity.setBookingCapacityPerSlot(location.bookingCapacityPerSlot());
            entity.updateDetails(
                location.name(), location.address(), location.city(), location.province(),
                location.geoPoint().latitude(), location.geoPoint().longitude(), location.deliveryRadiusMeters());
            entity.replaceOpeningHours(entriesOf(location));
        } else {
            entity = new LocationJpaEntity(
                location.id(), location.businessId().value(), location.name(), location.address(), location.city(),
                location.province(), location.geoPoint().latitude(), location.geoPoint().longitude(),
                location.status().name(), location.deliveryRadiusMeters(), entriesOf(location),
                location.bookingCapacityPerSlot(), location.createdAt());
        }
        jpaRepository.save(entity);
    }

    private Location toDomain(LocationJpaEntity entity) {
        return Location.reconstitute(
            entity.getId(),
            TenantId.of(entity.getBusinessId()),
            entity.getName(),
            entity.getAddress(),
            entity.getCity(),
            entity.getProvince(),
            new GeoPoint(entity.getLatitude(), entity.getLongitude()),
            LocationStatus.valueOf(entity.getStatus()),
            entity.getDeliveryRadiusMeters(),
            new OpeningHours(entity.getOpeningHours().stream()
                .map(entry -> new DaySchedule(
                    DayOfWeek.valueOf(entry.getDayOfWeek()), entry.getOpensAt(), entry.getClosesAt()))
                .toList()),
            entity.getBookingCapacityPerSlot(), entity.getCreatedAt());
    }

    private List<OpeningHoursEntry> entriesOf(Location location) {
        return location.openingHours().days().stream()
            .map(schedule -> new OpeningHoursEntry(
                location.businessId().value(), schedule.day().name(), schedule.opensAt(), schedule.closesAt()))
            .toList();
    }
}
