package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.deliverydispatch.domain.OnlineSessionRepository;
import com.amansi.driveridentity.application.DriverAvailabilityService;
import com.amansi.driveridentity.domain.DriverAvailability;
import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.GeoPoint;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Map;
import java.util.UUID;

@Service
public class DriverPresenceService {

    private final DriverAvailabilityService availability;
    private final DriverLocationStore locations;
    private final OnlineSessionRepository sessions;
    private final DispatchPolicy policy;
    private final Clock clock;

    public DriverPresenceService(
            DriverAvailabilityService availability, DriverLocationStore locations, OnlineSessionRepository sessions,
            DispatchPolicy policy, Clock clock) {
        this.availability = availability;
        this.locations = locations;
        this.sessions = sessions;
        this.policy = policy;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public DriverPresenceView presenceOf(UUID driverId) {
        var position = locations.positionOf(driverId);
        return new DriverPresenceView(availability.availabilityOf(driverId), position.isPresent(), position.orElse(null));
    }

    @Transactional
    public DriverPresenceView goOnline(UUID driverId, GeoPoint point) {
        availability.goOnline(driverId);
        var now = clock.instant();
        locations.report(driverId, point, now);
        sessions.openIfNone(driverId, now);
        return presenceOf(driverId);
    }

    @Transactional
    public DriverPresenceView goOffline(UUID driverId) {
        availability.goOffline(driverId);
        locations.forget(driverId);
        sessions.closeOpen(driverId, clock.instant());
        return presenceOf(driverId);
    }

    public DriverPresenceView reportLocation(UUID driverId, GeoPoint point) {
        if (availability.availabilityOf(driverId) == DriverAvailability.OFFLINE) {
            throw new ConflictException("go online before sharing your location", "DRIVER_OFFLINE", Map.of());
        }
        var now = clock.instant();
        var wasReachable = locations.positionOf(driverId).isPresent();
        locations.report(driverId, point, now);
        if (!wasReachable) {
            sessions.openIfNone(driverId, now);
        }
        return presenceOf(driverId);
    }

    public int closeLapsedSessions() {
        var closeAt = clock.instant().minus(policy.heartbeatTimeout());
        var lapsed = sessions.driversWithOpenSession().stream()
            .filter(driverId -> locations.positionOf(driverId).isEmpty())
            .toList();
        lapsed.forEach(driverId -> sessions.closeOpen(driverId, closeAt));
        return lapsed.size();
    }
}
