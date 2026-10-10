package com.amansi.notifications.interfaces;

import com.amansi.cartordering.application.OrderPaid;
import com.amansi.deliverydispatch.application.DispatchFailed;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.testsupport.AdminTokens;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.RecordingPushSender;
import com.amansi.testsupport.RecordingPushSenderConfiguration;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Set;
import java.util.UUID;
import java.util.function.BooleanSupplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(RecordingPushSenderConfiguration.class)
class WebPushIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String VENDOR_PATH = "/api/v1/vendor/devices/push-token";
    private static final String ADMIN_PATH = "/api/v1/admin/devices/push-token";

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;
    @Autowired RecordingPushSender sender;
    @Autowired ApplicationEventPublisher events;
    @Autowired TransactionTemplate transaction;
    @Autowired RoleRepository roleRepository;
    @Autowired AdminUserRepository adminUserRepository;
    @Autowired PasswordEncoder passwordEncoder;
    @Autowired Clock clock;

    StorefrontSeed seed;
    UUID chezAwa;
    UUID chezMoussa;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        sender.reset();
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        chezAwa = seed.business("Chez Awa", "ACTIVE");
        chezMoussa = seed.business("Chez Moussa", "ACTIVE");
    }

    private String staffOf(UUID business) {
        return staffOf(business, "OWNER");
    }

    private String staffOf(UUID business, String role) {
        return "Bearer " + tokenService.issueAccessToken(
            seed.staffAccount(business, role), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private static MockHttpServletRequestBuilder register(String path, String authorization, String token) {
        return put(path).header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON)
            .content("{\"token\":\"%s\",\"platform\":\"WEB\",\"locale\":\"en\"}".formatted(token));
    }

    private void publish(Object event) {
        transaction.executeWithoutResult(status -> events.publishEvent(event));
    }

    private void waitForPushes(int count) {
        waitUntil(() -> sender.sent().size() >= count);
        pause();
    }

    private static void waitUntil(BooleanSupplier condition) {
        var deadline = Instant.now().plus(Duration.ofSeconds(10));
        while (!condition.getAsBoolean() && Instant.now().isBefore(deadline)) {
            pause();
        }
    }

    private static void pause() {
        try {
            Thread.sleep(300);
        } catch (InterruptedException interrupted) {
            Thread.currentThread().interrupt();
        }
    }

    @Test
    void aNewPaidOrderReachesEveryStaffBrowserOfThatRestaurantOnly() throws Exception {
        mockMvc.perform(register(VENDOR_PATH, staffOf(chezAwa), "owner-browser")).andExpect(status().isNoContent());
        mockMvc.perform(register(VENDOR_PATH, staffOf(chezAwa, "MANAGER"), "cashier-browser")).andExpect(status().isNoContent());
        mockMvc.perform(register(VENDOR_PATH, staffOf(chezMoussa), "rival-browser")).andExpect(status().isNoContent());

        publish(new OrderPaid(UUID.randomUUID(), chezAwa, UUID.randomUUID(), "AMS-1"));
        waitForPushes(2);

        assertThat(sender.sent()).extracting(sent -> sent.token())
            .containsExactlyInAnyOrder("owner-browser", "cashier-browser");
        assertThat(sender.sent()).allSatisfy(sent -> {
            assertThat(sent.platform()).isEqualTo(PushPlatform.WEB);
            assertThat(sent.message().title()).isEqualTo("New order");
            assertThat(sent.message().data()).containsEntry("path", "/orders/active").containsEntry("type", "NEW_ORDER");
            assertThat(sent.message().title() + sent.message().body()).doesNotContain("AMS-1");
        });
    }

    @Test
    void aStaffMemberWhoLoggedOutNoLongerReceivesTheOrders() throws Exception {
        var owner = staffOf(chezAwa);
        mockMvc.perform(register(VENDOR_PATH, owner, "owner-browser")).andExpect(status().isNoContent());
        mockMvc.perform(delete(VENDOR_PATH).header("Authorization", owner)).andExpect(status().isNoContent());

        publish(new OrderPaid(UUID.randomUUID(), chezAwa, UUID.randomUUID(), "AMS-2"));
        pause();
        pause();

        assertThat(sender.sent()).isEmpty();
    }

    @Test
    void theVendorRouteRefusesOtherActorsAndAnonymousCallers() throws Exception {
        var customer = "Bearer " + tokenService.issueAccessToken(
            UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(register(VENDOR_PATH, customer, "t")).andExpect(status().isUnauthorized());
        mockMvc.perform(put(VENDOR_PATH).contentType(MediaType.APPLICATION_JSON)
            .content("{\"token\":\"t\",\"platform\":\"WEB\",\"locale\":\"en\"}")).andExpect(status().isUnauthorized());
        mockMvc.perform(delete(VENDOR_PATH)).andExpect(status().isUnauthorized());
    }

    @Test
    void anAdminWithABrowserRegisteredIsToldWhenNoRiderCanBeFound() throws Exception {
        var adminTokens = new AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock);
        var admin = adminTokens.bearerWith(Set.of());
        mockMvc.perform(register(ADMIN_PATH, admin, "admin-browser")).andExpect(status().isNoContent());

        publish(new DispatchFailed(UUID.randomUUID(), UUID.randomUUID(), "AMS-3", chezAwa, "Chez Awa"));
        waitForPushes(1);

        assertThat(sender.sent()).anySatisfy(sent -> {
            assertThat(sent.token()).isEqualTo("admin-browser");
            assertThat(sent.platform()).isEqualTo(PushPlatform.WEB);
            assertThat(sent.message().title()).isEqualTo("No rider found");
            assertThat(sent.message().data()).containsEntry("path", "/delivery/live");
        });
    }

    @Test
    void theAdminRouteRefusesVendorStaffAndAnonymousCallers() throws Exception {
        mockMvc.perform(register(ADMIN_PATH, staffOf(chezAwa), "t")).andExpect(status().isUnauthorized());
        mockMvc.perform(delete(ADMIN_PATH)).andExpect(status().isUnauthorized());
    }
}
