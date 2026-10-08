package com.amansi.chat.interfaces;

import com.amansi.cartordering.application.OrderReadyForPickup;
import com.amansi.deliverydispatch.application.DispatchJob;
import com.amansi.deliverydispatch.application.DispatchService;
import com.amansi.deliverydispatch.application.DriverDeliveryService;
import com.amansi.deliverydispatch.application.DriverPresenceService;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.testsupport.AdminTokens;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.InMemoryDocumentStorageConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.RecordingPushSender;
import com.amansi.testsupport.RecordingPushSenderConfiguration;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.BooleanSupplier;

import static com.amansi.testsupport.DispatchScenario.ONE_KM_AWAY;
import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import({RecordingPushSenderConfiguration.class, InMemoryDocumentStorageConfiguration.class})
abstract class ChatTestBase extends PostgresRedisIntegrationTest {

    @Autowired protected MockMvc mockMvc;
    @Autowired protected ObjectMapper objectMapper;
    @Autowired protected TokenService tokenService;
    @Autowired protected DriverAccountRepository accounts;
    @Autowired protected DispatchService dispatch;
    @Autowired protected DriverDeliveryService deliveries;
    @Autowired protected DriverPresenceService presence;
    @Autowired protected DeliveryTaskRepository tasks;
    @Autowired protected RecordingPushSender pushes;
    @Autowired protected DispatchJob dispatchJob;
    @Autowired protected RoleRepository roleRepository;
    @Autowired protected AdminUserRepository adminUserRepository;
    @Autowired protected PasswordEncoder passwordEncoder;
    @Autowired protected Clock clock;

    protected StorefrontSeed seed;
    protected DispatchScenario scenario;
    protected UUID customerId;
    protected UUID businessId;
    protected UUID staffAccountId;
    protected UUID riderId;
    protected UUID orderId;
    protected UUID taskId;
    protected OrderReadyForPickup event;
    protected String customer;
    protected String vendor;
    protected String rider;

    @BeforeEach
    void buildTheWorld() {
        SharedContainers.flushRedis();
        pushes.reset();
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new DispatchScenario(accounts, seed);
        customerId = UUID.randomUUID();
        riderId = scenario.approvedDriver();
        event = scenario.readyOrder(customerId, Instant.now());
        businessId = event.businessId();
        orderId = event.orderId();
        staffAccountId = seed.staffAccount(businessId);
        customer = bearer(customerId, ActorType.CUSTOMER);
        vendor = bearer(staffAccountId, ActorType.VENDOR_STAFF);
        rider = bearer(riderId, ActorType.DRIVER);
        dispatch.createTaskFor(event);
        taskId = tasks.findByOrderId(orderId).orElseThrow().id();
    }

    protected String bearer(UUID accountId, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(accountId, type, TokenPurpose.ACCESS, Duration.ofMinutes(30));
    }

    protected String adminBearer(Set<Permission> permissions) {
        return new AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock).bearerWith(permissions);
    }

    protected void assignRider() {
        presence.goOnline(riderId, ONE_KM_AWAY);
        dispatchJob.runOnce();
        dispatch.acceptOffer(riderId, deliveries.currentOffer(riderId).orElseThrow().offer().id());
    }

    protected UUID anotherOrderFromTheSameRestaurant() {
        return seed.order(customerId, businessId, event.locationId(), "AMS-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase(), "READY_FOR_PICKUP");
    }

    protected void pickUp() {
        advanceUntil(DeliveryStatus.PICKED_UP);
    }

    protected void reachTheCustomer() {
        advanceUntil(DeliveryStatus.ARRIVED_AT_CUSTOMER);
    }

    protected void deliverWithTheRightCode() {
        advanceUntil(DeliveryStatus.ARRIVED_AT_CUSTOMER);
        deliveries.complete(riderId, taskId, tasks.findById(taskId).orElseThrow().deliveryCode());
    }

    private void advanceUntil(DeliveryStatus target) {
        var current = tasks.findById(taskId).orElseThrow().status();
        for (var step : List.of(
                DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR,
                DeliveryStatus.PICKED_UP, DeliveryStatus.EN_ROUTE_TO_CUSTOMER)) {
            if (step.ordinal() >= current.ordinal() && step.ordinal() < target.ordinal()) {
                deliveries.advance(riderId, taskId, step);
            }
        }
    }

    protected String strangerCustomer() {
        var stranger = bearer(UUID.randomUUID(), ActorType.CUSTOMER);
        strangers.add(stranger);
        return stranger;
    }

    private final java.util.Set<String> strangers = new java.util.HashSet<>();

    protected String base(String authorization) {
        if (authorization.equals(customer) || strangers.contains(authorization)) {
            return "/api/v1/customer/chat";
        }
        if (authorization.equals(rider)) {
            return "/api/v1/driver/chat";
        }
        return "/api/v1/vendor/chat";
    }

    protected ResultActions getAs(String authorization, String path) throws Exception {
        return mockMvc.perform(get(base(authorization) + path).header("Authorization", authorization));
    }

    protected ResultActions postAs(String authorization, String path, String body) throws Exception {
        return mockMvc.perform(jsonPost(base(authorization) + path, authorization, body));
    }

    protected MockHttpServletRequestBuilder jsonPost(String url, String authorization, String body) {
        return post(url).header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON).content(body);
    }

    protected JsonNode read(ResultActions result) throws Exception {
        return objectMapper.readTree(result.andReturn().getResponse().getContentAsString());
    }

    protected JsonNode conversations(String authorization) throws Exception {
        return read(getAs(authorization, "/conversations"));
    }

    protected JsonNode conversationWith(String authorization, String counterpartRole) throws Exception {
        for (var conversation : conversations(authorization)) {
            if (conversation.get("counterpart").get("role").asText().equals(counterpartRole)
                    && !conversation.get("kind").asText().equals("SUPPORT")) {
                return conversation;
            }
        }
        throw new AssertionError("no " + counterpartRole + " conversation for this actor");
    }

    protected UUID supportConversationOf(String authorization) throws Exception {
        for (var conversation : conversations(authorization)) {
            if (conversation.get("kind").asText().equals("SUPPORT")) {
                return UUID.fromString(conversation.get("id").asText());
            }
        }
        throw new AssertionError("no support conversation");
    }

    protected String text(UUID clientMessageId, String body) {
        return "{\"clientMessageId\":\"%s\",\"kind\":\"TEXT\",\"body\":\"%s\"}".formatted(clientMessageId, body);
    }

    protected JsonNode send(String authorization, UUID conversationId, String body) throws Exception {
        return read(postAs(authorization, "/conversations/" + conversationId + "/messages", text(UUID.randomUUID(), body)));
    }

    protected void await(BooleanSupplier condition) {
        for (var attempt = 0; attempt < 100 && !condition.getAsBoolean(); attempt++) {
            try {
                Thread.sleep(100);
            } catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
                return;
            }
        }
        assertThat(condition.getAsBoolean()).isTrue();
    }
}
