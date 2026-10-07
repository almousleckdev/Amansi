package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.deliverydispatch.domain.RoadRoute;
import com.amansi.driveridentity.application.DriverCardQueryService;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
import java.util.UUID;

@Service
public class CustomerDeliveryService {

    private static final Duration ARRIVAL_WINDOW = Duration.ofMinutes(15);

    private final DeliveryTaskRepository tasks;
    private final DriverLocationStore locations;
    private final DriverCardQueryService drivers;
    private final TravelEstimator estimator;
    private final Clock clock;

    public CustomerDeliveryService(
            DeliveryTaskRepository tasks, DriverLocationStore locations, DriverCardQueryService drivers,
            TravelEstimator estimator, Clock clock) {
        this.tasks = tasks;
        this.locations = locations;
        this.drivers = drivers;
        this.estimator = estimator;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public CustomerDeliveryView trackingOf(UUID customerId, UUID orderId) {
        var task = tasks.findByOrderId(orderId)
            .filter(found -> found.customerId().equals(customerId))
            .orElseThrow(() -> new ResourceNotFoundException("delivery not found"));
        var driverId = task.driverId();
        if (driverId == null || !task.status().isInProgress()) {
            return new CustomerDeliveryView(task, null, null, null, null, null, null);
        }
        var showCode = task.status() != DeliveryStatus.UNASSIGNED;
        var position = locations.positionOf(driverId).orElse(null);
        var route = position == null ? null : routeFrom(task, position.point());
        var remaining = position == null ? null : remainingLegFrom(task, position.point(), route);
        return new CustomerDeliveryView(
            task, showCode ? task.deliveryCode() : null, drivers.find(driverId).orElse(null), position,
            remaining, remaining == null ? null : arrivalAfter(task, remaining), route);
    }

    private GeoPoint targetOf(DeliveryTask task) {
        return task.status().hasBeenPickedUp() ? task.dropoff().point() : task.pickup().point();
    }

    private RoadRoute routeFrom(DeliveryTask task, GeoPoint from) {
        return estimator.routeBetween(from, targetOf(task)).orElse(null);
    }

    private TravelLeg remainingLegFrom(DeliveryTask task, GeoPoint from, @Nullable RoadRoute route) {
        return route == null ? estimator.legBetween(from, targetOf(task)) : estimator.legAlong(route);
    }

    private ArrivalWindow arrivalAfter(DeliveryTask task, TravelLeg remaining) {
        var totalMinutes = task.status().hasBeenPickedUp()
            ? remaining.minutes()
            : remaining.minutes() + estimator.legBetween(task.pickup().point(), task.dropoff().point()).minutes();
        var earliest = clock.instant().plus(Duration.ofMinutes(totalMinutes));
        return new ArrivalWindow(earliest, earliest.plus(ARRIVAL_WINDOW));
    }
}
