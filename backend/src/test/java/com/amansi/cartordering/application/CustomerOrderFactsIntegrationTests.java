package com.amansi.cartordering.application;

import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.ReferralSeed;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
class CustomerOrderFactsIntegrationTests extends PostgresIntegrationTest {

    @Autowired CustomerOrderFacts facts;

    StorefrontSeed seed;
    ReferralSeed referralSeed;
    UUID businessId;
    UUID locationId;
    UUID customer;

    @BeforeEach
    void seedData() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        referralSeed = new ReferralSeed(postgres.getJdbcUrl());
        businessId = seed.business("Chez Awa", "ACTIVE");
        locationId = seed.location(businessId, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        customer = UUID.randomUUID();
    }

    private UUID order(String status) {
        return seed.order(customer, businessId, locationId, "AMS-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase(), status);
    }

    @Test
    void aCustomerWithoutOrdersHasNoFacts() {
        assertThat(facts.hasOrdered(customer)).isFalse();
        assertThat(facts.hasReceivedAnOrder(customer)).isFalse();
        assertThat(facts.hasPaidOrderInProgress(customer)).isFalse();
        assertThat(facts.firstDeliveredOrder(customer, 0)).isEmpty();
    }

    @Test
    void anyOrderCountsAsHavingOrderedEvenUnpaidOrCancelled() {
        order("PENDING_PAYMENT");

        assertThat(facts.hasOrdered(customer)).isTrue();
        assertThat(facts.hasReceivedAnOrder(customer)).isFalse();
    }

    @Test
    void onlyAPaidOrderThatIsStillRunningCountsAsInProgress() {
        order("PENDING_PAYMENT");
        referralSeed.markCancelled(order("PLACED"));
        assertThat(facts.hasPaidOrderInProgress(customer)).isFalse();

        referralSeed.markPaidInProgress(order("PLACED"));

        assertThat(facts.hasPaidOrderInProgress(customer)).isTrue();
    }

    @Test
    void aDeliveredOrderCountsAsReceivedAndIsTheFirstQualifyingOne() {
        var delivered = order("READY_FOR_PICKUP");
        referralSeed.markDelivered(delivered, 4_500);

        assertThat(facts.hasReceivedAnOrder(customer)).isTrue();
        var first = facts.firstDeliveredOrder(customer, 0).orElseThrow();
        assertThat(first.orderId()).isEqualTo(delivered);
        assertThat(first.foodSubtotalMinorUnits()).isEqualTo(4_500);
    }

    @Test
    void theEarliestDeliveredOrderWinsAndTheMinimumSubtotalIsRespected() throws InterruptedException {
        var small = order("READY_FOR_PICKUP");
        referralSeed.markDelivered(small, 1_000);
        Thread.sleep(20);
        var large = order("READY_FOR_PICKUP");
        referralSeed.markDelivered(large, 8_000);

        assertThat(facts.firstDeliveredOrder(customer, 0).orElseThrow().orderId()).isEqualTo(small);
        assertThat(facts.firstDeliveredOrder(customer, 5_000).orElseThrow().orderId()).isEqualTo(large);
        assertThat(facts.firstDeliveredOrder(customer, 9_000)).isEmpty();
    }

    @Test
    void anotherCustomersOrdersAreNeverCounted() {
        referralSeed.markDelivered(seed.order(UUID.randomUUID(), businessId, locationId, "AMS-OTHER001", "READY_FOR_PICKUP"), 5_000);

        assertThat(facts.hasOrdered(customer)).isFalse();
        assertThat(facts.firstDeliveredOrder(customer, 0)).isEmpty();
    }
}
