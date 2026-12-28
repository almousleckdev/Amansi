package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.deliverydispatch.domain.DriverFix;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.deliverydispatch.domain.FixOutcome;
import com.amansi.deliverydispatch.domain.LocationFixPolicy;
import com.amansi.deliverydispatch.domain.OnlineSessionRepository;
import com.amansi.driveridentity.application.DriverAvailabilityService;
import com.amansi.driveridentity.domain.DriverAvailability;
import com.amansi.platform.api.ConflictException;
import io.micrometer.core.instrument.MeterRegistry;
import org.springframework.context.ApplicationEventPublisher;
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
    private final MeterRegistry meters;
    private final DeliveryTaskRepository tasks;
    private final TrackingBroadcaster tracking;
    private final ApplicationEventPublisher events;

    public DriverPresenceService(
            DriverAvailabilityService availability, DriverLocationStore locations, OnlineSessionRepository sessions,
            DispatchPolicy policy, Clock clock, MeterRegistry meters, DeliveryTaskRepository tasks,
            TrackingBroadcaster tracking, ApplicationEventPublisher events) {
        this.availability = availability;
        this.locations = locations;
        this.sessions = sessions;
        this.policy = policy;
        this.clock = clock;
        this.meters = meters;
        this.tasks = tasks;
        this.tracking = tracking;
        this.events = events;
    }

    @Transactional(readOnly = true)
    public DriverPresenceView presenceOf(UUID driverId) {
        var position = locations.positionOf(driverId);
        return new DriverPresenceView(availability.availabilityOf(driverId), position.isPresent(), position.orElse(null));
    }

    @Transactional
    public DriverPresenceView goOnline(UUID driverId, DriverFix fix) {
        var now = clock.instant();
        LocationFixPolicy.requireTrustworthy(fix, now);
        availability.goOnline(driverId);
        store(driverId, fix);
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

    public DriverPresenceView reportLocation(UUID driverId, DriverFix fix) {
        var current = availability.availabilityOf(driverId);
        if (current == DriverAvailability.OFFLINE) {
            throw new ConflictException("go online before sharing your location", "DRIVER_OFFLINE", Map.of());
        }
        var now = clock.instant();
        LocationFixPolicy.requireTrustworthy(fix, now);
        var wasReachable = locations.positionOf(driverId).isPresent();
        var outcome = store(driverId, fix);
        if (outcome == FixOutcome.STORED) {
            if (!wasReachable) {
                sessions.openIfNone(driverId, now);
            }
            if (current == DriverAvailability.ON_DELIVERY) {
                tasks.findInProgressByDriver(driverId).ifPresent(task -> tracking.positionAccepted(task.id(), fix));
            }
        }
        return presenceOf(driverId);
    }

    private FixOutcome store(UUID driverId, DriverFix fix) {
        if (!LocationFixPolicy.isAccurateEnough(fix)) {
            return ignored(FixOutcome.IGNORED_INACCURATE);
        }
        if (!locations.report(driverId, fix)) {
            return ignored(FixOutcome.IGNORED_NOT_NEWER);
        }
        return FixOutcome.STORED;
    }

    private FixOutcome ignored(FixOutcome outcome) {
        meters.counter("dispatch.location.ignored", "reason", outcome.name()).increment();
        return outcome;
    }

    @Transactional
    public int closeLapsedSessions() {
        var closeAt = clock.instant().minus(policy.heartbeatTimeout());
        var closed = 0;
        for (var driverId : sessions.driversWithOpenSession()) {
            if (locations.positionOf(driverId).isEmpty() && sessions.closeOpen(driverId, closeAt)) {
                events.publishEvent(new DriverSessionLapsed(driverId));
                closed++;
            }
        }
        return closed;
    }
}
