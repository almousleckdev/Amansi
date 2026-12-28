package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.DispatchJob;
import com.amansi.deliverydispatch.application.DispatchService;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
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
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(properties = "amansi.dispatch.hide-phone-numbers=true")
@AutoConfigureMockMvc
@ActiveProfiles("test")
class HiddenPhoneNumbersIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String DRIVER = "/api/v1/driver";
    private static final String HIDDEN = "\\d\\*{6}\\d";

    @Autowired MockMvc mockMvc;
    @Autowired ObjectMapper objectMapper;
    @Autowired TokenService tokenService;
    @Autowired DriverAccountRepository accounts;
    @Autowired DriverProfileRepository profiles;
    @Autowired DeliveryTaskRepository tasks;
    @Autowired DispatchJob job;
    @Autowired DispatchService dispatch;
    @Autowired RoleRepository roleRepository;
    @Autowired AdminUserRepository adminUserRepository;
    @Autowired PasswordEncoder passwordEncoder;
    @Autowired Clock clock;

    private DispatchScenario scenario;
    private AdminTokens adminTokens;
    private UUID driverId;
    private String driverPhone;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new DispatchScenario(accounts, seed);
        adminTokens = new AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock);
        driverId = scenario.approvedDriver();
        profiles.save(DriverProfile.startFor(driverId, clock.instant()));
        driverPhone = accounts.findById(driverId).orElseThrow().phoneNumber().value();
    }

    @Test
    void theRiderAndTheCustomerNeverReceiveEachOthersNumber() throws Exception {
        var customerId = UUID.randomUUID();
        var customer = bearer(customerId, ActorType.CUSTOMER);
        var driver = bearer(driverId, ActorType.DRIVER);
        var event = scenario.readyOrder(customerId, clock.instant());
        dispatch.createTaskFor(event);
        var deliveryId = tasks.findByOrderId(event.orderId()).orElseThrow().id();
        body(json(post(DRIVER + "/presence/online"), driver, position()));
        job.runOnce();

        var offer = body(get(DRIVER + "/offers/current").header("Authorization", driver));
        assertThat(offer.toString()).doesNotContain(event.recipientPhone());
        assertHidden(body(post(DRIVER + "/offers/" + offer.get("id").asString() + "/accept")
            .header("Authorization", driver)), event.recipientPhone());
        for (var step : new String[] {
                "ASSIGNED", "EN_ROUTE_TO_VENDOR", "ARRIVED_AT_VENDOR", "PICKED_UP", "EN_ROUTE_TO_CUSTOMER"}) {
            assertHidden(body(json(post(DRIVER + "/deliveries/" + deliveryId + "/advance"), driver,
                "{\"expectedStatus\":\"" + step + "\"}")), event.recipientPhone());
        }
        assertHidden(body(get(DRIVER + "/deliveries/current").header("Authorization", driver)), event.recipientPhone());
        assertHidden(body(get(DRIVER + "/deliveries/" + deliveryId).header("Authorization", driver)), event.recipientPhone());

        var tracking = body(get("/api/v1/customer/orders/" + event.orderId() + "/delivery").header("Authorization", customer));
        assertThat(tracking.toString()).doesNotContain(driverPhone);
        assertThat(tracking.get("driver").get("phoneNumber").asString()).matches(HIDDEN);
        assertThat(tracking.get("dropoff").get("recipientPhone").asString()).isEqualTo(event.recipientPhone());
        assertThat(tracking.get("pickup").get("phoneNumber").asString()).isEqualTo("+22370000001");

        assertHidden(body(json(post(DRIVER + "/deliveries/" + deliveryId + "/complete"), driver,
            "{\"code\":\"" + tracking.get("deliveryCode").asString() + "\"}")), event.recipientPhone());
        assertThat(body(get(DRIVER + "/deliveries/history").param("outcome", "DELIVERED").header("Authorization", driver))
            .toString()).doesNotContain(event.recipientPhone());
        assertThat(body(get("/api/v1/admin/deliveries/" + deliveryId)
            .header("Authorization", adminTokens.bearerWith(Set.of(Permission.DELIVERY_READ))))
            .get("dropoff").get("recipientPhone").asString()).isEqualTo(event.recipientPhone());
    }

    private static void assertHidden(JsonNode delivery, String phoneNumber) {
        assertThat(delivery.toString()).doesNotContain(phoneNumber);
        assertThat(delivery.get("dropoff").get("recipientPhone").asString()).matches(HIDDEN);
        assertThat(delivery.get("pickup").get("phoneNumber").asString()).isEqualTo("+22370000001");
    }

    private String position() {
        return "{\"latitude\":12.6482,\"longitude\":-8.0029,\"accuracyMeters\":10,\"recordedAt\":\""
            + new DriverFixes(() -> clock).nextInstant() + "\",\"mocked\":false}";
    }

    private String bearer(UUID accountId, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(accountId, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private JsonNode body(MockHttpServletRequestBuilder request) throws Exception {
        return objectMapper.readTree(
            mockMvc.perform(request).andExpect(status().isOk()).andReturn().getResponse().getContentAsString());
    }

    private static MockHttpServletRequestBuilder json(MockHttpServletRequestBuilder request, String token, String content) {
        return request.header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(content);
    }
}
