package com.amansi.vendormanagement.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.LocalTime;

import static org.assertj.core.api.Assertions.assertThat;

class OrderingEligibilityTests {

    private static final Instant NOON = Instant.parse("2026-09-25T12:00:00Z");
    private static final OpeningHours EIGHT_TO_TEN = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));

    private static LocationAvailability availability(LocationStatus status, OpeningHours hours) {
        return LocationAvailability.of(status, hours, NOON, OperatingZone.MALI);
    }

    @Test
    void openStatusInsideHoursIsOpen() {
        assertThat(availability(LocationStatus.OPEN, EIGHT_TO_TEN)).isEqualTo(LocationAvailability.OPEN);
    }

    @Test
    void openStatusOutsideHoursIsOutsideOpeningHours() {
        var lateShift = OpeningHours.everyDay(LocalTime.of(13, 0), LocalTime.of(22, 0));

        assertThat(availability(LocationStatus.OPEN, lateShift)).isEqualTo(LocationAvailability.OUTSIDE_OPENING_HOURS);
    }

    @Test
    void openStatusWithNoHoursOnRecordIsOutsideOpeningHours() {
        assertThat(availability(LocationStatus.OPEN, null)).isEqualTo(LocationAvailability.OUTSIDE_OPENING_HOURS);
    }

    @Test
    void closedStatusWinsEvenInsideHours() {
        assertThat(availability(LocationStatus.CLOSED, EIGHT_TO_TEN)).isEqualTo(LocationAvailability.CLOSED);
    }

    @Test
    void temporarilyUnavailableStatusWinsEvenInsideHours() {
        assertThat(availability(LocationStatus.TEMPORARILY_UNAVAILABLE, EIGHT_TO_TEN))
            .isEqualTo(LocationAvailability.TEMPORARILY_UNAVAILABLE);
    }

    @Test
    void openAndDeliverableCanOrder() {
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.OPEN, 5000, 1200.0)).isNull();
    }

    @Test
    void openWithoutAPinCanOrder() {
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.OPEN, 5000, null)).isNull();
    }

    @Test
    void customerExactlyOnTheRadiusCanOrder() {
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.OPEN, 5000, 5000.0)).isNull();
    }

    @Test
    void customerBeyondTheRadiusCannotOrder() {
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.OPEN, 5000, 5000.1))
            .isEqualTo(CannotOrderReason.OUTSIDE_DELIVERY_AREA);
    }

    @Test
    void inactiveBusinessBlocksBeforeAnythingElse() {
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.SUSPENDED, LocationAvailability.CLOSED, 5000, 9999.0))
            .isEqualTo(CannotOrderReason.BUSINESS_NOT_ACTIVE);
    }

    @Test
    void availabilityBlocksBeforeDeliveryArea() {
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.CLOSED, 5000, 9999.0))
            .isEqualTo(CannotOrderReason.LOCATION_CLOSED);
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.TEMPORARILY_UNAVAILABLE, 5000, 9999.0))
            .isEqualTo(CannotOrderReason.LOCATION_TEMPORARILY_UNAVAILABLE);
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.OUTSIDE_OPENING_HOURS, 5000, 9999.0))
            .isEqualTo(CannotOrderReason.OUTSIDE_OPENING_HOURS);
    }

    @Test
    void distanceEqualToTheRadiusIsDeliverable() {
        assertThat(OrderingEligibility.isDeliverable(5000, 5000.0)).isTrue();
    }

    @Test
    void distanceJustOverTheRadiusIsNotDeliverable() {
        assertThat(OrderingEligibility.isDeliverable(5000, 5000.1)).isFalse();
    }
}
