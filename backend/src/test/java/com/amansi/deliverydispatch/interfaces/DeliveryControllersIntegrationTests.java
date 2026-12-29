package com.amansi.deliverydispatch.interfaces;

import org.springframework.mock.web.MockMultipartFile;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import com.amansi.deliverydispatch.application.DispatchJob;
import com.amansi.deliverydispatch.application.DispatchService;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.testsupport.AdminTokens;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.DriverFixes;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Set;
import java.util.TreeSet;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.notNullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class DeliveryControllersIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String DRIVER = "/api/v1/driver";
    private static final Set<String> PRESENCE_KEYS = Set.of("availability", "reachable", "position");
    private static final Set<String> OFFER_KEYS = Set.of(
        "id", "expiresAt", "deliveryId", "orderReference", "pickup", "dropoff", "itemCount", "deliveryFee",
        "driverEarning", "toPickup", "delivery");
    private static final Set<String> DELIVERY_KEYS = Set.of(
        "id", "orderId", "orderReference", "status", "itemCount", "pickup", "dropoff", "deliveryFee", "driverEarning",
        "remaining", "delivery", "reachedAt", "route", "restaurantLogoUrl", "customerPhotoUrl");
    private static final Set<String> PICKUP_KEYS = Set.of("name", "address", "phoneNumber", "latitude", "longitude");
    private static final Set<String> DROPOFF_KEYS = Set.of(
        "landmark", "address", "note", "recipientName", "recipientPhone", "latitude", "longitude");
    private static final Set<String> TRACKING_KEYS = Set.of(
        "id", "status", "deliveryCode", "driver", "driverPosition", "remaining", "arrival", "pickup", "dropoff",
        "reachedAt", "route");

    @Autowired MockMvc mockMvc;
    @Autowired ObjectMapper objectMapper;
    @Autowired TokenService tokenService;
    @Autowired DriverAccountRepository accounts;
    @Autowired DeliveryTaskRepository tasks;
    @Autowired DispatchJob job;
    @Autowired DispatchService dispatch;
    @Autowired RoleRepository roleRepository;
    @Autowired AdminUserRepository adminUserRepository;
    @Autowired PasswordEncoder passwordEncoder;
    @Autowired Clock clock;
    final DriverFixes fixes = new DriverFixes(() -> clock);

    StorefrontSeed seed;
    DispatchScenario scenario;
    AdminTokens adminTokens;
    UUID driverId;
    String driver;
    UUID customerId;
    String customer;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new DispatchScenario(accounts, seed);
        adminTokens = new AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock);
        driverId = scenario.approvedDriver();
        driver = bearer(driverId, ActorType.DRIVER);
        customerId = UUID.randomUUID();
        customer = bearer(customerId, ActorType.CUSTOMER);
    }

    private String bearer(UUID accountId, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(accountId, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private static void assertExactKeys(JsonNode node, Set<String> keys) {
        assertThat(node.isObject()).isTrue();
        assertThat(new TreeSet<>(node.propertyNames())).containsExactlyInAnyOrderElementsOf(keys);
    }

    private JsonNode body(MockHttpServletRequestBuilder request) throws Exception {
        var response = mockMvc.perform(request).andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        return objectMapper.readTree(response);
    }

    private MockHttpServletRequestBuilder json(MockHttpServletRequestBuilder request, String token, String content) {
        return request.header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(content);
    }

    private String location(double latitude, double longitude) {
        return fix(latitude, longitude, 10, fixes.nextInstant(), false);
    }

    private static String fix(double latitude, double longitude, double accuracy, Instant recordedAt, boolean mocked) {
        return "{\"latitude\":" + latitude + ",\"longitude\":" + longitude + ",\"accuracyMeters\":" + accuracy
            + ",\"recordedAt\":\"" + recordedAt + "\",\"mocked\":" + mocked + "}";
    }

    private void goOnlineAt(double latitude, double longitude) throws Exception {
        mockMvc.perform(json(post(DRIVER + "/presence/online"), driver, location(latitude, longitude)))
            .andExpect(status().isOk());
    }

    @Test
    void removingADeliveryFromTheHistoryNeedsTheDriverAndAnUnknownOneIsNotFound() throws Exception {
        var path = DRIVER + "/deliveries/" + UUID.randomUUID() + "/history";

        mockMvc.perform(delete(path)).andExpect(status().isUnauthorized());
        mockMvc.perform(delete(path).header("Authorization", driver)).andExpect(status().isNotFound());
    }

    @Test
    void everyDriverRouteNeedsADriverToken() throws Exception {
        var routes = new MockHttpServletRequestBuilder[] {
            get(DRIVER + "/presence"), get(DRIVER + "/summary/today"), post(DRIVER + "/presence/online"), post(DRIVER + "/presence/offline"),
            put(DRIVER + "/presence/location"), get(DRIVER + "/offers/current"),
            post(DRIVER + "/offers/" + UUID.randomUUID() + "/accept"),
            post(DRIVER + "/offers/" + UUID.randomUUID() + "/decline"), get(DRIVER + "/deliveries/current"),
            get(DRIVER + "/deliveries/history").param("outcome", "DELIVERED"),
            get(DRIVER + "/deliveries/" + UUID.randomUUID()),
            post(DRIVER + "/deliveries/" + UUID.randomUUID() + "/advance"),
            post(DRIVER + "/deliveries/" + UUID.randomUUID() + "/complete"),
            post(DRIVER + "/deliveries/" + UUID.randomUUID() + "/complete-with-proof"),
            post(DRIVER + "/deliveries/" + UUID.randomUUID() + "/release")};

        for (var route : routes) {
            mockMvc.perform(route).andExpect(status().isUnauthorized());
            mockMvc.perform(route.header("Authorization", customer)).andExpect(status().isUnauthorized());
        }
    }

    @Test
    void theCustomerTrackingRouteAndTheAdminRoutesRefuseTheWrongActors() throws Exception {
        var orderId = UUID.randomUUID();

        mockMvc.perform(get("/api/v1/customer/orders/" + orderId + "/delivery")).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/customer/orders/" + orderId + "/delivery").header("Authorization", driver))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/admin/deliveries").header("Authorization", driver))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/admin/deliveries").header("Authorization", adminTokens.bearerWith(Set.of(Permission.ORDER_READ))))
            .andExpect(status().isForbidden());
    }

    @Test
    void presenceFollowsTheDriverOnlineAndOffline() throws Exception {
        assertExactKeys(body(get(DRIVER + "/presence").header("Authorization", driver)), PRESENCE_KEYS);
        mockMvc.perform(get(DRIVER + "/presence").header("Authorization", driver))
            .andExpect(jsonPath("$.availability").value("OFFLINE"))
            .andExpect(jsonPath("$.reachable").value(false));

        mockMvc.perform(json(post(DRIVER + "/presence/online"), driver, location(12.6482, -8.0029)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.availability").value("ONLINE_AVAILABLE"))
            .andExpect(jsonPath("$.reachable").value(true))
            .andExpect(jsonPath("$.position.latitude").value(12.6482));
        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, location(12.65, -8.0)))
            .andExpect(status().isOk()).andExpect(jsonPath("$.position.longitude").value(-8.0));
        mockMvc.perform(post(DRIVER + "/presence/offline").header("Authorization", driver))
            .andExpect(status().isOk()).andExpect(jsonPath("$.availability").value("OFFLINE"));
    }

    @Test
    void badCoordinatesAndOfflineLocationReportsAreRefused() throws Exception {
        mockMvc.perform(json(post(DRIVER + "/presence/online"), driver, location(120, -8.0)))
            .andExpect(status().isBadRequest());
        mockMvc.perform(json(post(DRIVER + "/presence/online"), driver, "{}")).andExpect(status().isBadRequest());
        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, location(12.6, -8.0)))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("DRIVER_OFFLINE"));
    }

    @Test
    void aSimulatedLocationIsRefusedWithAnExplicitCode() throws Exception {
        goOnlineAt(12.6482, -8.0029);

        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, fix(12.65, -8.0, 10, fixes.nextInstant(), true)))
            .andExpect(status().isUnprocessableEntity()).andExpect(jsonPath("$.code").value("LOCATION_MOCKED"));
        mockMvc.perform(get(DRIVER + "/presence").header("Authorization", driver))
            .andExpect(jsonPath("$.position.latitude").value(12.6482));
    }

    @Test
    void aFixFromAPhoneClockFarFromTheServerIsRefused() throws Exception {
        goOnlineAt(12.6482, -8.0029);
        var tooOld = clock.instant().minusSeconds(121);
        var tooNew = clock.instant().plusSeconds(121);

        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, fix(12.65, -8.0, 10, tooOld, false)))
            .andExpect(status().isUnprocessableEntity()).andExpect(jsonPath("$.code").value("LOCATION_CLOCK_SKEW"));
        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, fix(12.65, -8.0, 10, tooNew, false)))
            .andExpect(status().isUnprocessableEntity()).andExpect(jsonPath("$.code").value("LOCATION_CLOCK_SKEW"));
    }

    @Test
    void anInaccurateFixIsAnsweredButDoesNotMoveTheDriver() throws Exception {
        goOnlineAt(12.6482, -8.0029);

        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, fix(12.7, -8.1, 101, fixes.nextInstant(), false)))
            .andExpect(status().isOk()).andExpect(jsonPath("$.position.latitude").value(12.6482));
    }

    @Test
    void anOlderFixIsAnsweredButDoesNotMoveTheDriverBackwards() throws Exception {
        goOnlineAt(12.6482, -8.0029);
        var newer = fixes.nextInstant().plusSeconds(10);
        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, fix(12.66, -8.0, 10, newer, false)))
            .andExpect(status().isOk()).andExpect(jsonPath("$.position.latitude").value(12.66));

        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, fix(12.65, -8.0, 10, newer.minusSeconds(5), false)))
            .andExpect(status().isOk()).andExpect(jsonPath("$.position.latitude").value(12.66));
    }

    @Test
    void theAccuracyTheFixTimeAndTheMockFlagAreRequired() throws Exception {
        goOnlineAt(12.6482, -8.0029);
        var base = "\"latitude\":12.65,\"longitude\":-8.0";

        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, "{" + base + ",\"recordedAt\":\"" + fixes.nextInstant() + "\",\"mocked\":false}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, "{" + base + ",\"accuracyMeters\":10,\"mocked\":false}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, "{" + base + ",\"accuracyMeters\":10,\"recordedAt\":\"" + fixes.nextInstant() + "\"}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, fix(12.65, -8.0, 0, fixes.nextInstant(), false)))
            .andExpect(status().isBadRequest());
    }

    @Test
    void theExactBodyTheRiderAppSendsIsAcceptedWithItsMillisecondsSpeedAndHeading() throws Exception {
        goOnlineAt(12.6482, -8.0029);
        var recordedAt = fixes.nextInstant().truncatedTo(java.time.temporal.ChronoUnit.SECONDS).toString().replace("Z", ".000Z");
        var body = "{\"latitude\":12.7,\"longitude\":-8.2,\"accuracyMeters\":5.0,\"recordedAt\":\"" + recordedAt
            + "\",\"mocked\":false,\"speedMetersPerSecond\":6.5,\"headingDegrees\":270.0}";

        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, body))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.position.latitude").value(12.7))
            .andExpect(jsonPath("$.position.longitude").value(-8.2));
    }

    @Test
    void aSpeedBelowZeroAndAHeadingAboveACircleAreRefused() throws Exception {
        goOnlineAt(12.6482, -8.0029);
        var recordedAt = fixes.nextInstant();
        var base = "\"latitude\":12.7,\"longitude\":-8.2,\"accuracyMeters\":5,\"recordedAt\":\"" + recordedAt + "\",\"mocked\":false";

        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, "{" + base + ",\"speedMetersPerSecond\":-1}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(json(put(DRIVER + "/presence/location"), driver, "{" + base + ",\"headingDegrees\":361}"))
            .andExpect(status().isBadRequest());
    }

    @Test
    void aDriverWhoIsNotApprovedCannotGoOnline() throws Exception {
        var pending = bearer(scenario.pendingDriver(), ActorType.DRIVER);

        mockMvc.perform(json(post(DRIVER + "/presence/online"), pending, location(12.6, -8.0)))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("DRIVER_NOT_APPROVED"));
    }

    @Test
    void theDaySummaryStartsEmptyAndCountsOnlineTime() throws Exception {
        assertExactKeys(body(get(DRIVER + "/summary/today").header("Authorization", driver)),
            Set.of("deliveries", "earning", "onlineSeconds"));
        mockMvc.perform(get(DRIVER + "/summary/today").header("Authorization", driver))
            .andExpect(jsonPath("$.deliveries").value(0))
            .andExpect(jsonPath("$.earning.amountMinorUnits").value(0))
            .andExpect(jsonPath("$.earning.currency").value("XOF"))
            .andExpect(jsonPath("$.onlineSeconds").value(0));

        goOnlineAt(12.6482, -8.0029);

        mockMvc.perform(get(DRIVER + "/summary/today").header("Authorization", driver))
            .andExpect(status().isOk()).andExpect(jsonPath("$.onlineSeconds").value(org.hamcrest.Matchers.greaterThanOrEqualTo(0)));
    }

    @Test
    void thereIsNoContentWhenThereIsNoOfferOrDelivery() throws Exception {
        mockMvc.perform(get(DRIVER + "/offers/current").header("Authorization", driver)).andExpect(status().isNoContent());
        mockMvc.perform(get(DRIVER + "/deliveries/current").header("Authorization", driver)).andExpect(status().isNoContent());
        mockMvc.perform(get(DRIVER + "/deliveries/history").param("outcome", "DELIVERED").header("Authorization", driver))
            .andExpect(status().isOk()).andExpect(jsonPath("$.items", hasSize(0))).andExpect(jsonPath("$.total").value(0));
        mockMvc.perform(get(DRIVER + "/deliveries/history").header("Authorization", driver))
            .andExpect(status().isBadRequest());
    }

    @Test
    void aDeliveryGoesFromTheVendorReadyButtonToDeliveredThroughEveryActor() throws Exception {
        var business = seed.business("Le Jardin", "ACTIVE");
        var location = seed.location(business, "Jardin Hamdallaye", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "00:00", "23:59");
        var category = seed.category("Mains", "ACTIVE");
        var product = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        var orderId = seed.orderWithTotal(
            customerId, business, location, "AMS-E2E00001", "PENDING_PAYMENT", 6890, clock.instant());
        seed.orderLine(orderId, business, product, 2, 2500);
        seed.markOrderPaid(orderId, clock.instant());
        seed.setOrderStatus(orderId, "PREPARING");
        var vendor = bearer(seed.staffAccount(business, "OWNER"), ActorType.VENDOR_STAFF);
        goOnlineAt(12.6482, -8.0);

        mockMvc.perform(post("/api/v1/vendor/orders/" + orderId + "/ready").header("Authorization", vendor))
            .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("READY_FOR_PICKUP"));
        waitForTask(orderId);
        job.runOnce();

        var offer = body(get(DRIVER + "/offers/current").header("Authorization", driver));
        assertExactKeys(offer, OFFER_KEYS);
        assertExactKeys(offer.get("pickup"), PICKUP_KEYS);
        assertExactKeys(offer.get("dropoff"), DROPOFF_KEYS);
        assertThat(offer.get("dropoff").get("recipientName").isNull()).isTrue();
        assertThat(offer.get("dropoff").get("recipientPhone").isNull()).isTrue();
        assertThat(offer.get("dropoff").get("note").isNull()).isTrue();
        assertThat(offer.get("dropoff").get("landmark").asString()).isEmpty();
        assertThat(offer.get("orderReference").asString()).isEqualTo("AMS-E2E00001");
        assertThat(offer.get("pickup").get("name").asString()).isEqualTo("Le Jardin");
        assertThat(offer.get("itemCount").asInt()).isEqualTo(2);
        assertThat(offer.get("driverEarning").get("amountMinorUnits").asLong())
            .isEqualTo(offer.get("deliveryFee").get("amountMinorUnits").asLong() - 150);

        var delivery = body(post(DRIVER + "/offers/" + offer.get("id").asString() + "/accept").header("Authorization", driver));
        assertExactKeys(delivery, DELIVERY_KEYS);
        assertThat(delivery.get("status").asString()).isEqualTo("ASSIGNED");
        assertThat(delivery.get("restaurantLogoUrl").asString()).isEqualTo("https://img.test/logo.png");
        var deliveryId = delivery.get("id").asString();
        mockMvc.perform(post(DRIVER + "/offers/" + offer.get("id").asString() + "/accept").header("Authorization", driver))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("OFFER_NO_LONGER_AVAILABLE"));

        var tracking = body(get("/api/v1/customer/orders/" + orderId + "/delivery").header("Authorization", customer));
        assertExactKeys(tracking, TRACKING_KEYS);
        var code = tracking.get("deliveryCode").asString();
        assertThat(code).matches("\\d{4}");

        mockMvc.perform(json(post(DRIVER + "/deliveries/" + deliveryId + "/advance"), driver, "{\"expectedStatus\":\"ARRIVED_AT_VENDOR\"}"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("DELIVERY_STATE_CONFLICT"));
        for (var step : new String[] {
                "ASSIGNED", "EN_ROUTE_TO_VENDOR", "ARRIVED_AT_VENDOR", "PICKED_UP", "EN_ROUTE_TO_CUSTOMER"}) {
            mockMvc.perform(json(post(DRIVER + "/deliveries/" + deliveryId + "/advance"), driver, "{\"expectedStatus\":\"" + step + "\"}"))
                .andExpect(status().isOk());
        }
        mockMvc.perform(get(DRIVER + "/deliveries/current").header("Authorization", driver))
            .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("ARRIVED_AT_CUSTOMER"));

        var wrong = code.equals("0000") ? "1111" : "0000";
        mockMvc.perform(json(post(DRIVER + "/deliveries/" + deliveryId + "/complete"), driver, "{\"code\":\"" + wrong + "\"}"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("WRONG_DELIVERY_CODE"));
        mockMvc.perform(json(post(DRIVER + "/deliveries/" + deliveryId + "/complete"), driver, "{\"code\":\"" + code + "\"}"))
            .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("DELIVERED"));

        assertThat(seed.orderStatus(orderId)).isEqualTo("DELIVERED");
        mockMvc.perform(get("/api/v1/vendor/orders/" + orderId).header("Authorization", vendor))
            .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("DELIVERED"))
            .andExpect(jsonPath("$.deliveredAt").value(notNullValue()));
        mockMvc.perform(get(DRIVER + "/deliveries/history").param("outcome", "DELIVERED").header("Authorization", driver))
            .andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].orderReference").value("AMS-E2E00001"))
            .andExpect(jsonPath("$.items[0].delivery.distanceMeters").value(notNullValue()))
            .andExpect(jsonPath("$.items[0].delivery.minutes").value(notNullValue()));
        mockMvc.perform(get(DRIVER + "/presence").header("Authorization", driver))
            .andExpect(jsonPath("$.availability").value("ONLINE_AVAILABLE"));
        mockMvc.perform(get("/api/v1/customer/orders/" + orderId + "/delivery").header("Authorization", bearer(UUID.randomUUID(), ActorType.CUSTOMER)))
            .andExpect(status().isNotFound());
    }

    @Test
    void anAdminSeesAndResolvesAFailedDelivery() throws Exception {
        var event = scenario.readyOrder(customerId, clock.instant());
        dispatch.createTaskFor(event);
        var task = tasks.findByOrderId(event.orderId()).orElseThrow();
        task.failDispatch(clock.instant());
        tasks.save(task);
        var reader = adminTokens.bearerWith(Set.of(Permission.DELIVERY_READ));
        var manager = adminTokens.bearerWith(Set.of(Permission.DELIVERY_READ, Permission.DELIVERY_MANAGE));

        mockMvc.perform(get("/api/v1/admin/deliveries").param("status", "DISPATCH_FAILED").header("Authorization", reader))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].id").value(task.id().toString()))
            .andExpect(jsonPath("$.items[0].status").value("DISPATCH_FAILED"));
        mockMvc.perform(get("/api/v1/admin/deliveries").param("status", "DELIVERED").header("Authorization", reader))
            .andExpect(jsonPath("$.total").value(0));
        mockMvc.perform(post("/api/v1/admin/deliveries/" + task.id() + "/redispatch").header("Authorization", reader))
            .andExpect(status().isForbidden());

        goOnlineAt(12.6482, -8.0029);
        mockMvc.perform(json(post("/api/v1/admin/deliveries/" + task.id() + "/assign"), manager,
                "{\"driverId\":\"" + driverId + "\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("ASSIGNED"))
            .andExpect(jsonPath("$.driverId").value(driverId.toString()));
        mockMvc.perform(get(DRIVER + "/deliveries/current").header("Authorization", driver))
            .andExpect(status().isOk()).andExpect(jsonPath("$.id").value(task.id().toString()));
        mockMvc.perform(post("/api/v1/admin/deliveries/" + task.id() + "/redispatch").header("Authorization", manager))
            .andExpect(status().isConflict());
        mockMvc.perform(get("/api/v1/admin/deliveries/" + UUID.randomUUID()).header("Authorization", manager))
            .andExpect(status().isNotFound());
    }

    private void waitForTask(UUID orderId) throws InterruptedException {
        for (var attempt = 0; attempt < 100 && tasks.findByOrderId(orderId).isEmpty(); attempt++) {
            Thread.sleep(100);
        }
        assertThat(tasks.findByOrderId(orderId)).isPresent();
    }

    @Test
    void completingWithProofNeedsBothTheCodeAndThePhoto() throws Exception {
        var path = DRIVER + "/deliveries/" + UUID.randomUUID() + "/complete-with-proof";
        var photo = new MockMultipartFile("photo", "door.jpg", "image/jpeg", new byte[] {1});

        mockMvc.perform(multipart(path).file(photo).header("Authorization", driver)).andExpect(status().isBadRequest());
        mockMvc.perform(multipart(path).param("code", "1234").header("Authorization", driver))
            .andExpect(status().isBadRequest());
        mockMvc.perform(multipart(path).file(photo).param("code", "1234").header("Authorization", driver))
            .andExpect(status().isNotFound());
    }

    @Test
    void theArrivalProofIsOnlyForAdminsWhoReadDeliveries() throws Exception {
        var path = "/api/v1/admin/deliveries/" + UUID.randomUUID() + "/arrival-proof";

        mockMvc.perform(get(path).header("Authorization", driver)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(path).header("Authorization", adminTokens.bearerWith(Set.of(Permission.ORDER_READ))))
            .andExpect(status().isForbidden());
        mockMvc.perform(get(path).header("Authorization", adminTokens.bearerWith(Set.of(Permission.DELIVERY_READ))))
            .andExpect(status().isNoContent());
    }
}
