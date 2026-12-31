package com.amansi.notifications.domain;

import java.util.Arrays;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class OrderProgressStageTests {

    @Test
    void theRiderReachesTheRestaurantHalfwayToTheCustomer() {
        assertThat(OrderProgressStage.RIDER_TO_RESTAURANT.percent()).isLessThan(50);
        assertThat(OrderProgressStage.RIDER_AT_RESTAURANT.percent()).isEqualTo(50);
        assertThat(OrderProgressStage.RIDER_COMING.percent()).isBetween(51, 99);
        assertThat(OrderProgressStage.RIDER_ARRIVED.percent()).isEqualTo(100);
    }

    @Test
    void theProgressNeverGoesBack() {
        assertThat(Arrays.stream(OrderProgressStage.values()).map(OrderProgressStage::percent).toList()).isSorted();
    }
}
