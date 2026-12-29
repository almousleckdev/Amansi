package com.amansi.vendormanagement.interfaces;

import com.amansi.cartordering.application.OrderPaid;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.RecordingPushSender;
import com.amansi.testsupport.RecordingPushSenderConfiguration;
import com.amansi.testsupport.SentPush;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import com.jayway.jsonpath.JsonPath;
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
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(RecordingPushSenderConfiguration.class)
class PhoneAndBrowserSessionsIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String PHONE_NUMBER = "+22370000909";
    private static final String PASSWORD = "Mango#2026x";
    private static final String NEW_PASSWORD = "Papaya#2027x";
    private static final String PHONE = "\"PHONE\"";
    private static final String BROWSER = "\"BROWSER\"";
    private static final String PUSH_PATH = "/api/v1/vendor/devices/push-token";

    @Autowired MockMvc mockMvc;
    @Autowired PasswordEncoder passwordEncoder;
    @Autowired RecordingPushSender sender;
    @Autowired ApplicationEventPublisher events;
    @Autowired TransactionTemplate transaction;

    UUID business;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        sender.reset();
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        seed.staffAccountWithPassword(business, "OWNER", PHONE_NUMBER, passwordEncoder.encode(PASSWORD));
    }

    private ResultActions tryToSignIn(String device) throws Exception {
        return mockMvc.perform(post("/api/v1/vendor/auth/password/login").contentType(MediaType.APPLICATION_JSON)
            .content("{\"phoneNumber\":\"%s\",\"password\":\"%s\",\"device\":%s}".formatted(PHONE_NUMBER, PASSWORD, device)));
    }

    private String signIn(String device) throws Exception {
        return tryToSignIn(device).andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
    }

    private static String bearer(String session) {
        return "Bearer " + JsonPath.read(session, "$.accessToken");
    }

    private void assertOpen(String session) throws Exception {
        mockMvc.perform(get("/api/v1/vendor/staff/me").header("Authorization", bearer(session))).andExpect(status().isOk());
    }

    private void assertReplaced(String session) throws Exception {
        mockMvc.perform(get("/api/v1/vendor/staff/me").header("Authorization", bearer(session)))
            .andExpect(status().isUnauthorized()).andExpect(jsonPath("$.code").value("SESSION_REPLACED"));
        refresh(session).andExpect(status().isUnauthorized());
    }

    private ResultActions refresh(String session) throws Exception {
        return mockMvc.perform(post("/api/v1/vendor/auth/refresh").contentType(MediaType.APPLICATION_JSON)
            .content("{\"refreshToken\":\"%s\"}".formatted(JsonPath.<String>read(session, "$.refreshToken"))));
    }

    private void receiveAlertsOn(String session, String token, String platform) throws Exception {
        mockMvc.perform(put(PUSH_PATH).header("Authorization", bearer(session)).contentType(MediaType.APPLICATION_JSON)
                .content("{\"token\":\"%s\",\"platform\":\"%s\",\"locale\":\"fr\"}".formatted(token, platform)))
            .andExpect(status().isNoContent());
    }

    private List<String> devicesAlertedByAnOrder(int expected) throws InterruptedException {
        transaction.executeWithoutResult(status ->
            events.publishEvent(new OrderPaid(UUID.randomUUID(), business, UUID.randomUUID(), "AMS-1")));
        var deadline = Instant.now().plus(Duration.ofSeconds(10));
        while (sender.sent().size() < expected && Instant.now().isBefore(deadline)) {
            Thread.sleep(100);
        }
        Thread.sleep(500);
        return sender.sent().stream().map(SentPush::token).toList();
    }

    @Test
    void aPhoneAndABrowserStaySignedInTogether() throws Exception {
        var browser = signIn(BROWSER);
        var phone = signIn(PHONE);

        assertOpen(browser);
        assertOpen(phone);
        assertOpen(refresh(phone).andExpect(status().isOk()).andReturn().getResponse().getContentAsString());
        assertOpen(refresh(browser).andExpect(status().isOk()).andReturn().getResponse().getContentAsString());
        assertOpen(browser);
    }

    @Test
    void aSecondPhoneReplacesOnlyTheFirstPhone() throws Exception {
        var browser = signIn(BROWSER);
        var firstPhone = signIn(PHONE);
        var secondPhone = signIn(PHONE);

        assertReplaced(firstPhone);
        assertOpen(secondPhone);
        assertOpen(browser);
    }

    @Test
    void aSecondBrowserReplacesOnlyTheFirstBrowserEvenWhenThePanelDoesNotSayWhatItIs() throws Exception {
        var phone = signIn(PHONE);
        var firstBrowser = signIn(BROWSER);
        var secondBrowser = signIn("null");

        assertReplaced(firstBrowser);
        assertOpen(secondBrowser);
        assertOpen(phone);
    }

    @Test
    void anUnknownDeviceIsRefused() throws Exception {
        tryToSignIn("\"FRIDGE\"").andExpect(status().isBadRequest());
    }

    @Test
    void signingOutOfThePhoneLeavesTheBrowserSignedIn() throws Exception {
        var browser = signIn(BROWSER);
        var phone = signIn(PHONE);

        mockMvc.perform(post("/api/v1/vendor/auth/logout").header("Authorization", bearer(phone)))
            .andExpect(status().isNoContent());

        assertReplaced(phone);
        assertOpen(browser);
    }

    @Test
    void changingThePasswordEndsTheOtherDeviceOnly() throws Exception {
        var phone = signIn(PHONE);
        var browser = signIn(BROWSER);

        mockMvc.perform(post("/api/v1/vendor/staff/me/password").header("Authorization", bearer(browser))
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"currentPassword\":\"%s\",\"newPassword\":\"%s\"}".formatted(PASSWORD, NEW_PASSWORD)))
            .andExpect(status().is2xxSuccessful());

        assertReplaced(phone);
        assertOpen(browser);
    }

    @Test
    void bothDevicesCanOpenALiveConnection() throws Exception {
        for (var session : List.of(signIn(BROWSER), signIn(PHONE))) {
            mockMvc.perform(MockMvcRequestBuilders.post("/api/v1/vendor/delivery-tracking/ws-ticket")
                .header("Authorization", bearer(session))).andExpect(status().isOk());
        }
    }

    @Test
    void aNewOrderAlertsThePhoneAndTheBrowser() throws Exception {
        receiveAlertsOn(signIn(BROWSER), "browser", "WEB");
        receiveAlertsOn(signIn(PHONE), "phone", "ANDROID");

        assertThat(devicesAlertedByAnOrder(2)).containsExactlyInAnyOrder("browser", "phone");
    }

    @Test
    void aReplacedPhoneIsNoLongerAlertedEvenIfTheNewOneRefusesAlerts() throws Exception {
        receiveAlertsOn(signIn(BROWSER), "browser", "WEB");
        receiveAlertsOn(signIn(PHONE), "old-phone", "ANDROID");
        signIn(PHONE);

        assertThat(devicesAlertedByAnOrder(1)).containsExactly("browser");
    }

    @Test
    void aSecondPhoneTakesOverTheAlertsOfTheFirst() throws Exception {
        receiveAlertsOn(signIn(PHONE), "old-phone", "ANDROID");
        receiveAlertsOn(signIn(PHONE), "new-phone", "IOS");

        assertThat(devicesAlertedByAnOrder(1)).containsExactly("new-phone");
    }

    @Test
    void turningOffAlertsOnThePhoneKeepsThemOnTheBrowser() throws Exception {
        receiveAlertsOn(signIn(BROWSER), "browser", "WEB");
        var phone = signIn(PHONE);
        receiveAlertsOn(phone, "phone", "ANDROID");

        mockMvc.perform(delete(PUSH_PATH).header("Authorization", bearer(phone))).andExpect(status().isNoContent());

        assertThat(devicesAlertedByAnOrder(1)).containsExactly("browser");
    }
}
