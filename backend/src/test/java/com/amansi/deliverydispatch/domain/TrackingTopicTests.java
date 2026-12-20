package com.amansi.deliverydispatch.domain;

import org.junit.jupiter.api.Test;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class TrackingTopicTests {

    @Test
    void aDeliveryHasOneTopicAndTheTopicNamesTheDelivery() {
        var deliveryId = UUID.randomUUID();

        var topic = TrackingTopic.of(deliveryId);

        assertThat(topic).isEqualTo("/topic/tracking.delivery." + deliveryId);
        assertThat(TrackingTopic.deliveryIdOf(topic)).contains(deliveryId);
    }

    @Test
    void aDestinationThatIsNotATrackingTopicNamesNoDelivery() {
        assertThat(TrackingTopic.deliveryIdOf("/topic/chat.party.CUSTOMER." + UUID.randomUUID())).isEmpty();
        assertThat(TrackingTopic.deliveryIdOf("/topic/tracking.delivery.")).isEmpty();
        assertThat(TrackingTopic.deliveryIdOf("/topic/tracking.delivery.not-a-uuid")).isEmpty();
        assertThat(TrackingTopic.deliveryIdOf("/app/tracking.delivery." + UUID.randomUUID())).isEmpty();
    }

    @Test
    void aTopicWithAnythingAfterTheIdentifierIsRejected() {
        var deliveryId = UUID.randomUUID();

        assertThat(TrackingTopic.deliveryIdOf(TrackingTopic.of(deliveryId) + ".extra")).isEmpty();
        assertThat(TrackingTopic.deliveryIdOf(TrackingTopic.of(deliveryId) + "*")).isEmpty();
        assertThat(TrackingTopic.deliveryIdOf(TrackingTopic.of(deliveryId).toUpperCase())).isEmpty();
    }

    @Test
    void aShortOrUnpaddedIdentifierIsRejected() {
        assertThat(TrackingTopic.deliveryIdOf("/topic/tracking.delivery.1-1-1-1-1")).isEmpty();
    }
}
