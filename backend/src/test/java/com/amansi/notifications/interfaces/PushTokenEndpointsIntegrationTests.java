package com.amansi.notifications.interfaces;

import com.amansi.cartordering.application.OrderStatusChanged;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.RecordingPushSender;
import com.amansi.testsupport.RecordingPushSenderConfiguration;
import com.amansi.testsupport.SharedContainers;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Duration;
import java.time.Instant;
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
class PushTokenEndpointsIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String CUSTOMER_PATH = "/api/v1/customer/devices/push-token";
    private static final String DRIVER_PATH = "/api/v1/driver/devices/push-token";

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;
    @Autowired RecordingPushSender sender;
    @Autowired ApplicationEventPublisher events;
    @Autowired TransactionTemplate transaction;
    @Autowired AccountNotificationService inbox;

    UUID customerId;
    String customer;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        sender.reset();
        customerId = UUID.randomUUID();
        customer = bearer(customerId, ActorType.CUSTOMER);
    }

    private String bearer(UUID accountId, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(accountId, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private static String body(String token, String platform, String locale) {
        return "{\"token\":\"%s\",\"platform\":\"%s\",\"locale\":\"%s\"}".formatted(token, platform, locale);
    }

    private MockHttpServletRequestBuilder register(String path, String authorization, String content) {
        return put(path).header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON).content(content);
    }

    private void acceptOrderOf(UUID account) {
        transaction.executeWithoutResult(status -> events.publishEvent(
            new OrderStatusChanged(account, UUID.randomUUID(), "AMS-1", "Chez Awa", OrderStatus.ACCEPTED, null)));
        waitUntil(() -> !inbox.pageOf(account, PageRequest.of(0, 20, 50)).items().isEmpty());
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
    void aCustomerWhoRegisteredADeviceGetsAPushForAnOrderUpdate() throws Exception {
        mockMvc.perform(register(CUSTOMER_PATH, customer, body("token-a", "ANDROID", "en-US"))).andExpect(status().isNoContent());

        acceptOrderOf(customerId);

        assertThat(sender.sent()).singleElement().satisfies(sent -> {
            assertThat(sent.token()).isEqualTo("token-a");
            assertThat(sent.message().title()).isEqualTo("Order accepted");
            assertThat(sent.message().data()).containsEntry("type", "ORDER_ACCEPTED");
        });
    }

    @Test
    void withoutADeviceNothingIsPushedButTheNotificationIsStillKept() {
        acceptOrderOf(customerId);

        assertThat(sender.sent()).isEmpty();
        assertThat(inbox.pageOf(customerId, PageRequest.of(0, 20, 50)).items()).hasSize(1);
    }

    @Test
    void registeringAgainFromANewPhoneReplacesTheOldDevice() throws Exception {
        mockMvc.perform(register(CUSTOMER_PATH, customer, body("old-phone", "IOS", "fr"))).andExpect(status().isNoContent());
        mockMvc.perform(register(CUSTOMER_PATH, customer, body("new-phone", "ANDROID", "fr"))).andExpect(status().isNoContent());

        acceptOrderOf(customerId);

        assertThat(sender.sent()).singleElement().satisfies(sent -> assertThat(sent.token()).isEqualTo("new-phone"));
    }

    @Test
    void aCustomerKeepsASingleDeviceWhateverItsKind() throws Exception {
        mockMvc.perform(register(CUSTOMER_PATH, customer, body("phone", "ANDROID", "fr"))).andExpect(status().isNoContent());
        mockMvc.perform(register(CUSTOMER_PATH, customer, body("browser", "WEB", "fr"))).andExpect(status().isNoContent());

        acceptOrderOf(customerId);

        assertThat(sender.sent()).singleElement().satisfies(sent -> assertThat(sent.token()).isEqualTo("browser"));
    }

    @Test
    void aPhoneThatChangesAccountOnlyReceivesForTheAccountLoggedInNow() throws Exception {
        var otherCustomerId = UUID.randomUUID();
        mockMvc.perform(register(CUSTOMER_PATH, customer, body("shared-phone", "IOS", "fr"))).andExpect(status().isNoContent());
        mockMvc.perform(register(CUSTOMER_PATH, bearer(otherCustomerId, ActorType.CUSTOMER), body("shared-phone", "IOS", "fr")))
            .andExpect(status().isNoContent());

        acceptOrderOf(customerId);
        assertThat(sender.sent()).isEmpty();

        acceptOrderOf(otherCustomerId);
        assertThat(sender.sent()).singleElement().satisfies(sent -> assertThat(sent.token()).isEqualTo("shared-phone"));
    }

    @Test
    void loggingOutStopsThePushes() throws Exception {
        mockMvc.perform(register(CUSTOMER_PATH, customer, body("token-a", "ANDROID", "fr"))).andExpect(status().isNoContent());
        mockMvc.perform(delete(CUSTOMER_PATH).header("Authorization", customer)).andExpect(status().isNoContent());

        acceptOrderOf(customerId);

        assertThat(sender.sent()).isEmpty();
    }

    @Test
    void aDeadTokenIsForgottenAfterTheFirstFailedPush() throws Exception {
        mockMvc.perform(register(CUSTOMER_PATH, customer, body("dead-token", "ANDROID", "fr"))).andExpect(status().isNoContent());
        sender.answerWith(PushOutcome.TOKEN_INVALID);

        acceptOrderOf(customerId);
        sender.reset();
        acceptOrderOf(customerId);

        assertThat(sender.sent()).isEmpty();
    }

    @Test
    void aRiderRegistersOnTheRiderRouteOnly() throws Exception {
        var driver = bearer(UUID.randomUUID(), ActorType.DRIVER);

        mockMvc.perform(register(DRIVER_PATH, driver, body("rider-phone", "ANDROID", "fr"))).andExpect(status().isNoContent());
        mockMvc.perform(register(CUSTOMER_PATH, driver, body("rider-phone", "ANDROID", "fr"))).andExpect(status().isUnauthorized());
        mockMvc.perform(register(DRIVER_PATH, customer, body("customer-phone", "ANDROID", "fr"))).andExpect(status().isUnauthorized());
    }

    @Test
    void bothRoutesNeedALogin() throws Exception {
        mockMvc.perform(put(CUSTOMER_PATH).contentType(MediaType.APPLICATION_JSON).content(body("t", "ANDROID", "fr")))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(delete(DRIVER_PATH)).andExpect(status().isUnauthorized());
    }

    @Test
    void aMalformedRegistrationIsRefused() throws Exception {
        mockMvc.perform(register(CUSTOMER_PATH, customer, body("", "ANDROID", "fr"))).andExpect(status().isBadRequest());
        mockMvc.perform(register(CUSTOMER_PATH, customer, body("t", "WINDOWS", "fr"))).andExpect(status().isBadRequest());
        mockMvc.perform(register(CUSTOMER_PATH, customer, body("t", "ANDROID", "not a locale"))).andExpect(status().isBadRequest());
        mockMvc.perform(register(CUSTOMER_PATH, customer, "{}")).andExpect(status().isBadRequest());
    }
}
