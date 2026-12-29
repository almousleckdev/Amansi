package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.testsupport.DeliveryWorldTestBase;
import com.amansi.testsupport.StompTestSocket;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import tools.jackson.databind.JsonNode;

import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.TreeSet;
import java.util.UUID;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class DeliveryTrackingIntegrationTests extends DeliveryWorldTestBase {

    private static final String CUSTOMER_TICKET = "/api/v1/customer/delivery-tracking/ws-ticket";
    private static final String VENDOR_TICKET = "/api/v1/vendor/delivery-tracking/ws-ticket";
    private static final Duration LONG = Duration.ofSeconds(5);
    private static final Duration SHORT = Duration.ofMillis(700);

    @LocalServerPort int port;
    @Autowired StringRedisTemplate redis;
    @Autowired SimpMessagingTemplate messaging;

    private final List<StompTestSocket> open = new ArrayList<>();
    private int step;

    @AfterEach
    void closeSockets() {
        open.forEach(StompTestSocket::close);
    }

    private String topic() {
        return "/topic/tracking.delivery." + taskId;
    }

    private String ticketOf(String authorization, String path) throws Exception {
        var response = mockMvc.perform(post(path).header("Authorization", authorization)).andExpect(status().isOk())
            .andReturn().getResponse().getContentAsString();
        return objectMapper.readTree(response).get("ticket").asText();
    }

    private StompTestSocket socketOf(String authorization, String ticketPath) throws Exception {
        var socket = StompTestSocket.connect(port, ticketOf(authorization, ticketPath), objectMapper);
        open.add(socket);
        return socket;
    }

    private StompTestSocket followingAs(String authorization, String ticketPath, String destination) throws Exception {
        var socket = socketOf(authorization, ticketPath);
        socket.subscribe(destination);
        return socket;
    }

    private void moveRiderTo(double latitude) {
        presence.reportLocation(riderId, fixes.at(GeoPoint.of(latitude, -8.0029)));
    }

    private JsonNode firstPositionWhileMoving(StompTestSocket socket) throws Exception {
        for (var attempt = 0; attempt < 20; attempt++) {
            moveRiderTo(12.65 + attempt / 10_000.0);
            Optional<JsonNode> event = socket.nextOfType("POSITION", Duration.ofMillis(400));
            if (event.isPresent()) {
                return event.get();
            }
        }
        throw new AssertionError("no position reached the socket");
    }

    private List<JsonNode> positionSeenByBoth(StompTestSocket first, StompTestSocket second) throws Exception {
        for (var attempt = 0; attempt < 20; attempt++) {
            var latitude = 12.65 + attempt / 10_000.0;
            moveRiderTo(latitude);
            var seenFirst = positionAt(first, latitude);
            var seenSecond = positionAt(second, latitude);
            if (seenFirst.isPresent() && seenSecond.isPresent()) {
                return List.of(seenFirst.get(), seenSecond.get());
            }
        }
        throw new AssertionError("the two followers never saw the same position");
    }

    private Optional<JsonNode> positionAt(StompTestSocket socket, double latitude) throws Exception {
        var deadline = System.nanoTime() + Duration.ofMillis(400).toNanos();
        while (System.nanoTime() < deadline) {
            var event = socket.nextOfType("POSITION", Duration.ofMillis(100));
            if (event.isPresent() && event.get().get("latitude").asDouble() == latitude) {
                return event;
            }
        }
        return Optional.empty();
    }

    @Test
    void theCustomerOfTheDeliverySeesTheRiderMove() throws Exception {
        assignRider();
        var socket = followingAs(customer, CUSTOMER_TICKET, topic());

        var event = firstPositionWhileMoving(socket);

        assertThat(event.get("deliveryId").asText()).isEqualTo(taskId.toString());
        assertThat(event.get("latitude").asDouble()).isBetween(12.65, 12.66);
        assertThat(event.get("longitude").asDouble()).isEqualTo(-8.0029);
        assertThat(event.get("accuracyMeters").asDouble()).isEqualTo(10.0);
        assertThat(event.get("recordedAt").asText()).isNotBlank();
    }

    @Test
    void theVendorOfTheOrderSeesTheSameRiderMovement() throws Exception {
        assignRider();
        var customerSocket = followingAs(customer, CUSTOMER_TICKET, topic());
        var vendorSocket = followingAs(vendor, VENDOR_TICKET, topic());

        var seenByBoth = positionSeenByBoth(customerSocket, vendorSocket);

        assertThat(seenByBoth.get(0)).isEqualTo(seenByBoth.get(1));
        assertThat(seenByBoth.get(0).get("deliveryId").asText()).isEqualTo(taskId.toString());
    }

    @Test
    void positionsCarryNothingThatIsNotThePositionItself() throws Exception {
        assignRider();
        var socket = followingAs(customer, CUSTOMER_TICKET, topic());

        var event = firstPositionWhileMoving(socket);

        assertThat(new TreeSet<>(event.propertyNames().stream().toList()))
            .isSubsetOf("type", "deliveryId", "latitude", "longitude", "accuracyMeters", "headingDegrees",
                "speedMetersPerSecond", "recordedAt");
    }

    @Test
    void anotherCustomerCannotFollowTheDelivery() throws Exception {
        assignRider();
        var stranger = bearer(UUID.randomUUID(), ActorType.CUSTOMER);

        var socket = followingAs(stranger, CUSTOMER_TICKET, topic());

        socket.awaitClosed(LONG);
        assertThat(socket.isConnected()).isFalse();
    }

    @Test
    void theStaffOfAnotherBusinessCannotFollowTheDelivery() throws Exception {
        assignRider();
        var otherBusiness = seed.business("Chez Fanta", "ACTIVE");
        var outsider = bearer(seed.staffAccount(otherBusiness), ActorType.VENDOR_STAFF);

        var socket = followingAs(outsider, VENDOR_TICKET, topic());
        moveRiderTo(12.6503);

        socket.awaitClosed(LONG);
        assertThat(socket.isConnected()).isFalse();
        assertThat(socket.receivesNothingOfType("POSITION", SHORT)).isTrue();
    }

    @Test
    void theTicketEndpointsRefuseTheOtherKindsOfPerson() throws Exception {
        mockMvc.perform(post(CUSTOMER_TICKET).header("Authorization", vendor)).andExpect(status().is4xxClientError());
        mockMvc.perform(post(CUSTOMER_TICKET).header("Authorization", rider)).andExpect(status().is4xxClientError());
        mockMvc.perform(post(VENDOR_TICKET).header("Authorization", customer)).andExpect(status().is4xxClientError());
        mockMvc.perform(post(VENDOR_TICKET).header("Authorization", rider)).andExpect(status().is4xxClientError());
    }

    @Test
    void ticketsAreRefusedWithoutALogin() throws Exception {
        mockMvc.perform(post(CUSTOMER_TICKET)).andExpect(status().isUnauthorized());
        mockMvc.perform(post(VENDOR_TICKET)).andExpect(status().isUnauthorized());
    }

    @Test
    void aChatTicketCannotFollowADelivery() throws Exception {
        assignRider();
        var chatTicket = ticketOf(customer, "/api/v1/customer/chat/ws-ticket");
        var socket = StompTestSocket.connect(port, chatTicket, objectMapper);
        open.add(socket);

        socket.subscribe(topic());

        socket.awaitClosed(LONG);
        assertThat(socket.isConnected()).isFalse();
    }

    @Test
    void aTrackingTicketCannotListenToChat() throws Exception {
        var socket = socketOf(customer, CUSTOMER_TICKET);

        socket.subscribe("/topic/chat.party.CUSTOMER." + customerId);

        socket.awaitClosed(LONG);
        assertThat(socket.isConnected()).isFalse();
    }

    @Test
    void nobodyFollowsADeliveryThatHasNoRiderYet() throws Exception {
        var socket = followingAs(customer, CUSTOMER_TICKET, topic());

        socket.awaitClosed(LONG);
        assertThat(socket.isConnected()).isFalse();
    }

    @Test
    void nobodyFollowsADeliveryThatEnded() throws Exception {
        assignRider();
        deliverWithTheRightCode();

        var socket = followingAs(customer, CUSTOMER_TICKET, topic());

        socket.awaitClosed(LONG);
        assertThat(socket.isConnected()).isFalse();
    }

    @Test
    void aSubscriptionToAMadeUpOrMalformedDeliveryIsRefusedLikeAnyOther() throws Exception {
        assignRider();
        var unknown = socketOf(customer, CUSTOMER_TICKET);
        unknown.subscribe("/topic/tracking.delivery." + UUID.randomUUID());
        var malformed = socketOf(customer, CUSTOMER_TICKET);
        malformed.subscribe("/topic/tracking.delivery.*");

        unknown.awaitClosed(LONG);
        malformed.awaitClosed(LONG);
        assertThat(unknown.isConnected()).isFalse();
        assertThat(malformed.isConnected()).isFalse();
    }

    @Test
    void aClientCannotPublishIntoATrackingTopic() throws Exception {
        assignRider();
        var follower = followingAs(vendor, VENDOR_TICKET, topic());
        var forger = followingAs(customer, CUSTOMER_TICKET, topic());

        forger.send(topic());
        forger.send("/app/tracking/anything");

        forger.awaitClosed(LONG);
        assertThat(forger.isConnected()).isFalse();
        assertThat(follower.receivesNothingOfType("POSITION", SHORT)).isTrue();
        assertThat(follower.receivesNothingOfType("STATUS", SHORT)).isTrue();
    }

    @Test
    void theDeliveryStepsAndTheEndAreAnnouncedInOrder() throws Exception {
        assignRider();
        var vendorSocket = followingAs(vendor, VENDOR_TICKET, topic());
        var customerSocket = followingAs(customer, CUSTOMER_TICKET, topic());
        firstPositionWhileMoving(vendorSocket);
        firstPositionWhileMoving(customerSocket);

        pickUp();
        deliverWithTheRightCode();

        for (var socket : List.of(vendorSocket, customerSocket)) {
            assertThat(socket.nextOfType("STATUS", LONG).orElseThrow().get("status").asText())
                .isEqualTo(DeliveryStatus.EN_ROUTE_TO_VENDOR.name());
            var seen = new ArrayList<String>();
            JsonNode ended = null;
            while (ended == null) {
                var event = socket.next(LONG).orElseThrow(() -> new AssertionError("the end was never announced"));
                if (event.get("type").asText().equals("STATUS")) {
                    seen.add(event.get("status").asText());
                } else if (event.get("type").asText().equals("ENDED")) {
                    ended = event;
                }
            }
            assertThat(seen).containsSubsequence(
                DeliveryStatus.ARRIVED_AT_VENDOR.name(), DeliveryStatus.PICKED_UP.name(),
                DeliveryStatus.EN_ROUTE_TO_CUSTOMER.name(), DeliveryStatus.ARRIVED_AT_CUSTOMER.name(),
                DeliveryStatus.DELIVERED.name());
            assertThat(ended.get("reason").asText()).isEqualTo("DELIVERED");
            assertThat(ended.get("deliveryId").asText()).isEqualTo(taskId.toString());
        }
    }

    @Test
    void eventsSentBackToBackArriveInTheOrderTheyWereSent() throws Exception {
        assignRider();
        var socket = followingAs(customer, CUSTOMER_TICKET, topic());
        firstPositionWhileMoving(socket);
        var sent = IntStream.range(0, 500).boxed().toList();

        sent.forEach(number -> messaging.convertAndSend(
            topic(), "{\"type\":\"BURST\",\"number\":" + number + "}"));

        var received = new ArrayList<Integer>();
        while (received.size() < sent.size()) {
            received.add(socket.nextOfType("BURST", LONG).orElseThrow().get("number").asInt());
        }
        assertThat(received).isEqualTo(sent);
    }

    @Test
    void noPositionIsPublishedOnceTheDeliveryEnded() throws Exception {
        assignRider();
        var socket = followingAs(customer, CUSTOMER_TICKET, topic());
        firstPositionWhileMoving(socket);
        deliverWithTheRightCode();
        socket.nextOfType("ENDED", LONG).orElseThrow();

        moveRiderTo(12.69);
        moveRiderTo(12.691);

        assertThat(socket.receivesNothingOfType("POSITION", SHORT)).isTrue();
    }

    @Test
    void aCancelledDeliveryIsAnnouncedAsCancelled() throws Exception {
        assignRider();
        var socket = followingAs(customer, CUSTOMER_TICKET, topic());
        firstPositionWhileMoving(socket);

        dispatch.withdrawDeliveryOf(orderId);

        var ended = socket.nextOfType("ENDED", LONG).orElseThrow();
        assertThat(ended.get("reason").asText()).isEqualTo("CANCELLED");
    }

    @Test
    void aSecondLoginEndsTheSocket() throws Exception {
        assignRider();
        var socket = followingAs(customer, CUSTOMER_TICKET, topic());
        firstPositionWhileMoving(socket);

        bearer(customerId, ActorType.CUSTOMER);
        socket.subscribe("/topic/tracking.delivery." + UUID.randomUUID());

        socket.awaitClosed(LONG);
        assertThat(socket.isConnected()).isFalse();
    }

    @Test
    void aTicketWorksOnceOnly() throws Exception {
        var ticket = ticketOf(customer, CUSTOMER_TICKET);

        var first = StompTestSocket.connect(port, ticket, objectMapper);
        open.add(first);
        var second = StompTestSocket.attempt(port, ticket, objectMapper);
        open.add(second);

        assertThat(first.isConnected()).isTrue();
        assertThat(second.isConnected()).isFalse();
    }

    @Test
    void theRidersOwnTokenCannotBeUsedInPlaceOfATicket() throws Exception {
        var socket = StompTestSocket.attempt(port, rider.replace("Bearer ", ""), objectMapper);
        open.add(socket);

        assertThat(socket.isConnected()).isFalse();
    }

    @Test
    void onlyTheCurrentPositionIsKeptInRedisNoMatterHowManyAreReported() throws Exception {
        assignRider();
        var socket = followingAs(customer, CUSTOMER_TICKET, topic());
        firstPositionWhileMoving(socket);

        for (var index = 0; index < 30; index++) {
            moveRiderTo(12.66 + index / 10_000.0);
        }

        var dispatchKeys = redis.keys("dispatch:*");
        assertThat(dispatchKeys).contains("dispatch:driver-locations", "dispatch:driver-position:" + riderId);
        assertThat(dispatchKeys.stream().filter(key -> key.startsWith("dispatch:driver-position:")).count()).isEqualTo(1);
        assertThat(redis.keys("*")).noneMatch(key -> key.contains("history") || key.contains("track"));
    }

    @Test
    void theVendorSeesTheDeliveryOfItsOrderWithoutAnythingAboutTheCustomer() throws Exception {
        assignRider();
        moveRiderTo(12.651);

        var body = objectMapper.readTree(mockMvc.perform(
                get("/api/v1/vendor/delivery-tracking/orders/" + orderId).header("Authorization", vendor))
            .andExpect(status().isOk()).andReturn().getResponse().getContentAsString());

        assertThat(body.get("deliveryId").asText()).isEqualTo(taskId.toString());
        assertThat(body.get("status").asText()).isEqualTo("ASSIGNED");
        assertThat(body.get("restaurant").get("name").asText()).isEqualTo("Le Jardin");
        assertThat(body.get("riderPosition").get("latitude").asDouble()).isEqualTo(12.651);
        assertThat(new TreeSet<>(body.propertyNames().stream().toList()))
            .containsExactlyInAnyOrder("deliveryId", "status", "driverFirstName", "restaurant", "riderPosition");
        assertThat(body.toString()).doesNotContain(event.recipientPhone()).doesNotContain(event.recipientName())
            .doesNotContain("deliveryCode").doesNotContain("route").doesNotContain("dropoff");
    }

    @Test
    void anotherBusinessGetsNothingForTheOrder() throws Exception {
        assignRider();
        var outsider = bearer(seed.staffAccount(seed.business("Chez Fanta", "ACTIVE")), ActorType.VENDOR_STAFF);

        mockMvc.perform(get("/api/v1/vendor/delivery-tracking/orders/" + orderId).header("Authorization", outsider))
            .andExpect(status().isNotFound());
    }

    @Test
    void theVendorGetsNothingBeforeARiderIsAssignedOrAfterTheDeliveryEnded() throws Exception {
        var path = "/api/v1/vendor/delivery-tracking/orders/" + orderId;
        mockMvc.perform(get(path).header("Authorization", vendor)).andExpect(status().isNotFound());

        assignRider();
        mockMvc.perform(get(path).header("Authorization", vendor)).andExpect(status().isOk());

        deliverWithTheRightCode();
        mockMvc.perform(get(path).header("Authorization", vendor)).andExpect(status().isNotFound());
    }

    @Test
    void customersAndRidersCannotUseTheVendorEndpoint() throws Exception {
        assignRider();
        var path = "/api/v1/vendor/delivery-tracking/orders/" + orderId;

        mockMvc.perform(get(path)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(path).header("Authorization", customer)).andExpect(status().is4xxClientError());
        mockMvc.perform(get(path).header("Authorization", rider)).andExpect(status().is4xxClientError());
    }
}
