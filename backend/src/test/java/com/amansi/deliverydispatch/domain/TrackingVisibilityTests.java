package com.amansi.deliverydispatch.domain;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;

import java.util.UUID;

import static com.amansi.deliverydispatch.domain.DeliveryTaskFixtures.assignedTask;
import static com.amansi.deliverydispatch.domain.DeliveryTaskFixtures.newTask;
import static org.assertj.core.api.Assertions.assertThat;

class TrackingVisibilityTests {

    @ParameterizedTest
    @EnumSource(TrackingAudience.class)
    void theRiderIsVisibleOnlyWhileTheDeliveryIsInProgress(TrackingAudience audience) {
        for (var status : DeliveryStatus.values()) {
            assertThat(TrackingVisibility.isVisibleTo(audience, status))
                .as("%s sees the rider in %s", audience, status)
                .isEqualTo(status.isInProgress());
        }
    }

    @Test
    void theCustomerOfTheDeliveryMayFollowIt() {
        var task = assignedTask(UUID.randomUUID());

        assertThat(TrackingVisibility.mayFollow(TrackingAudience.CUSTOMER, task.customerId(), task)).isTrue();
    }

    @Test
    void anotherCustomerMayNotFollowIt() {
        var task = assignedTask(UUID.randomUUID());

        assertThat(TrackingVisibility.mayFollow(TrackingAudience.CUSTOMER, UUID.randomUUID(), task)).isFalse();
    }

    @Test
    void theBusinessOfTheDeliveryMayFollowIt() {
        var task = assignedTask(UUID.randomUUID());

        assertThat(TrackingVisibility.mayFollow(TrackingAudience.VENDOR, task.businessId(), task)).isTrue();
    }

    @Test
    void anotherBusinessMayNotFollowIt() {
        var task = assignedTask(UUID.randomUUID());

        assertThat(TrackingVisibility.mayFollow(TrackingAudience.VENDOR, UUID.randomUUID(), task)).isFalse();
    }

    @Test
    void aCustomerIdIsNeverAcceptedAsABusinessAndTheOtherWayRound() {
        var task = assignedTask(UUID.randomUUID());

        assertThat(TrackingVisibility.mayFollow(TrackingAudience.VENDOR, task.customerId(), task)).isFalse();
        assertThat(TrackingVisibility.mayFollow(TrackingAudience.CUSTOMER, task.businessId(), task)).isFalse();
    }

    @Test
    void nobodyMayFollowADeliveryWithoutARider() {
        var task = newTask();

        assertThat(TrackingVisibility.mayFollow(TrackingAudience.CUSTOMER, task.customerId(), task)).isFalse();
        assertThat(TrackingVisibility.mayFollow(TrackingAudience.VENDOR, task.businessId(), task)).isFalse();
    }

    @Test
    void nobodyMayFollowADeliveryThatEnded() {
        var driver = UUID.randomUUID();
        var task = assignedTask(driver);
        task.cancel(DeliveryTaskFixtures.NOW.plusSeconds(60));

        assertThat(TrackingVisibility.mayFollow(TrackingAudience.CUSTOMER, task.customerId(), task)).isFalse();
        assertThat(TrackingVisibility.mayFollow(TrackingAudience.VENDOR, task.businessId(), task)).isFalse();
    }
}
