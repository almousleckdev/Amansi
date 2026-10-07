package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.deliverydispatch.domain.DriverPosition;
import com.amansi.deliverydispatch.domain.DropoffPoint;
import com.amansi.deliverydispatch.domain.PickupPoint;
import com.amansi.deliverydispatch.domain.RoadRoute;
import com.amansi.deliverydispatch.domain.RoutePlanner;
import com.amansi.driveridentity.application.DriverCardQueryService;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import com.amansi.testsupport.MutableClock;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class CustomerDeliveryServiceTests {

    private static final Instant NOW = Instant.parse("2026-10-05T12:00:00Z");
    private static final GeoPoint RESTAURANT = GeoPoint.of(12.6347, -8.0169);
    private static final GeoPoint CUSTOMER = GeoPoint.of(12.6450, -8.0300);

    private final UUID customerId = UUID.randomUUID();
    private final UUID driverId = UUID.randomUUID();
    private final DeliveryTaskRepository tasks = mock(DeliveryTaskRepository.class);
    private final DriverLocationStore locations = mock(DriverLocationStore.class);
    private final DriverCardQueryService drivers = mock(DriverCardQueryService.class);
    private final MutableClock clock = new MutableClock(NOW);
    private RoutePlanner planner = (from, to) -> Optional.empty();

    private DeliveryTask assignedTask() {
        var task = DeliveryTask.create(
            UUID.randomUUID(), UUID.randomUUID(), customerId, "AMS-ABCDEFGH", "4821",
            new PickupPoint("Tadalate Food", "ACI 2000", "+22370000001", RESTAURANT),
            new DropoffPoint(CUSTOMER, "blue gate", null, null, null, null, null, "Awa", "+22370000000"),
            2, 2900, Money.of(922, CurrencyCode.XOF), Money.of(150, CurrencyCode.XOF), NOW);
        task.assignTo(driverId, NOW.plusSeconds(5));
        return task;
    }

    private CustomerDeliveryService service() {
        var policy = new DispatchPolicy(10_000, Duration.ofSeconds(30), 3, Duration.ofMinutes(10), Duration.ofSeconds(90), 5, 20, 200);
        return new CustomerDeliveryService(tasks, locations, drivers, new TravelEstimator(policy, planner), clock);
    }

    private DeliveryTask givenAssigned(DeliveryTask task) {
        when(tasks.findByOrderId(task.orderId())).thenReturn(Optional.of(task));
        when(drivers.find(driverId)).thenReturn(Optional.empty());
        return task;
    }

    @Test
    void theCustomerSeesTheRiderPositionTheRoadAndTheTimeAlongTheRoad() {
        var task = givenAssigned(assignedTask());
        var rider = GeoPoint.of(12.6500, -8.0200);
        when(locations.positionOf(driverId)).thenReturn(Optional.of(new DriverPosition(rider, NOW)));
        planner = (from, to) -> Optional.of(new RoadRoute(List.of(from, GeoPoint.of(12.6420, -8.0180), to), 4100, 9));

        var view = service().trackingOf(customerId, task.orderId());

        assertThat(view.driverPosition().point()).isEqualTo(rider);
        assertThat(view.route().points()).hasSize(3);
        assertThat(view.route().points().getLast()).isEqualTo(RESTAURANT);
        assertThat(view.remainingLeg().distanceMeters()).isEqualTo(4100);
        assertThat(view.remainingLeg().minutes()).isEqualTo(9);
    }

    @Test
    void theRoadHeadsToTheCustomerOnceTheOrderIsPickedUp() {
        var task = givenAssigned(assignedTask());
        task.advance(DeliveryStatus.ASSIGNED, NOW.plusSeconds(10));
        task.advance(DeliveryStatus.EN_ROUTE_TO_VENDOR, NOW.plusSeconds(20));
        task.advance(DeliveryStatus.ARRIVED_AT_VENDOR, NOW.plusSeconds(30));
        task.advance(DeliveryStatus.PICKED_UP, NOW.plusSeconds(40));
        when(locations.positionOf(driverId)).thenReturn(Optional.of(new DriverPosition(RESTAURANT, NOW)));
        planner = (from, to) -> Optional.of(new RoadRoute(List.of(from, to), 2900, 6));

        var view = service().trackingOf(customerId, task.orderId());

        assertThat(view.route().points().getLast()).isEqualTo(CUSTOMER);
    }

    @Test
    void theEstimateFallsBackToStraightLineTravelWhenNoRoadCanBePlanned() {
        var task = givenAssigned(assignedTask());
        when(locations.positionOf(driverId))
            .thenReturn(Optional.of(new DriverPosition(GeoPoint.of(12.6500, -8.0200), NOW)));

        var view = service().trackingOf(customerId, task.orderId());

        assertThat(view.route()).isNull();
        assertThat(view.remainingLeg()).isNotNull();
        assertThat(view.arrival()).isNotNull();
    }

    @Test
    void nothingIsShownAboutARiderWhoHasNotReportedAPosition() {
        var task = givenAssigned(assignedTask());
        when(locations.positionOf(driverId)).thenReturn(Optional.empty());

        var view = service().trackingOf(customerId, task.orderId());

        assertThat(view.driverPosition()).isNull();
        assertThat(view.route()).isNull();
    }

    @Test
    void aDifferentCustomerCannotFollowTheDelivery() {
        var task = givenAssigned(assignedTask());

        org.assertj.core.api.Assertions.assertThatThrownBy(() -> service().trackingOf(UUID.randomUUID(), task.orderId()))
            .isInstanceOf(com.amansi.platform.api.ResourceNotFoundException.class);
    }
}
