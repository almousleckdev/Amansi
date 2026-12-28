package com.amansi.notifications.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.notifications.application.CallPushService;
import com.amansi.notifications.domain.NotificationAccountDataEraser;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import java.time.Duration;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CallDeviceEndpointsIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String CUSTOMER = "/api/v1/customer/devices/";
    private static final String DRIVER = "/api/v1/driver/devices/";

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;
    @Autowired JdbcTemplate jdbc;
    @Autowired NotificationAccountDataEraser eraser;
    @Autowired CallPushService callPush;

    private final String iphone = (UUID.randomUUID().toString() + UUID.randomUUID()).replace("-", "");
    private final String android = "android-" + UUID.randomUUID();
    private UUID customerId;
    private String customer;

    @BeforeEach
    void signIn() {
        customerId = UUID.randomUUID();
        customer = bearer(customerId, ActorType.CUSTOMER);
    }

    @Test
    void anAccountRingsOnTheLastPhoneThatRegistered() throws Exception {
        call(CUSTOMER, customer, iphone(iphone)).andExpect(status().isNoContent());
        assertThat(phonesOf(customerId)).containsExactly("CUSTOMER IOS SANDBOX " + iphone);

        call(CUSTOMER, customer, android(android)).andExpect(status().isNoContent());
        assertThat(phonesOf(customerId)).containsExactly("CUSTOMER ANDROID null " + android);
    }

    @Test
    void aRidersPhoneBelongsToTheRiderApp() throws Exception {
        var riderId = UUID.randomUUID();

        call(DRIVER, bearer(riderId, ActorType.DRIVER), iphone(iphone)).andExpect(status().isNoContent());

        assertThat(phonesOf(riderId)).containsExactly("RIDER IOS SANDBOX " + iphone);
        call(DRIVER, customer, iphone(iphone)).andExpect(status().isUnauthorized());
    }

    @Test
    void aPhoneThatChangesAccountRingsOnlyForTheAccountSignedInNow() throws Exception {
        var otherId = UUID.randomUUID();
        call(CUSTOMER, customer, iphone(iphone));

        call(CUSTOMER, bearer(otherId, ActorType.CUSTOMER), iphone(iphone)).andExpect(status().isNoContent());

        assertThat(phonesOf(customerId)).isEmpty();
        assertThat(phonesOf(otherId)).hasSize(1);
    }

    @Test
    void signingOutStopsTheRinging() throws Exception {
        call(CUSTOMER, customer, iphone(iphone));
        mockMvc.perform(delete(CUSTOMER + "push-token").header("Authorization", customer)).andExpect(status().isNoContent());
        assertThat(phonesOf(customerId)).isEmpty();

        call(CUSTOMER, customer, iphone(iphone));
        mockMvc.perform(delete(CUSTOMER + "call-token").header("Authorization", customer)).andExpect(status().isNoContent());
        assertThat(phonesOf(customerId)).isEmpty();
    }

    @Test
    void aNewNotificationTokenOnTheSamePhoneKeepsTheRinging() throws Exception {
        call(CUSTOMER, customer, android(android));

        push(customer, "fcm-" + UUID.randomUUID(), "ANDROID");

        assertThat(callPush.canRing(customerId)).isTrue();
    }

    @Test
    void signingInOnAnotherPhoneStopsTheOldOneFromRingingAtOnce() throws Exception {
        call(CUSTOMER, customer, android(android));
        assertThat(callPush.canRing(customerId)).isTrue();

        bearer(customerId, ActorType.CUSTOMER);

        assertThat(callPush.canRing(customerId)).isFalse();
    }

    @Test
    void deletingTheAccountForgetsThePhone() throws Exception {
        call(CUSTOMER, customer, iphone(iphone));

        eraser.eraseFor(customerId);

        assertThat(phonesOf(customerId)).isEmpty();
    }

    @Test
    void aMalformedPhoneIsRefused() throws Exception {
        for (var body : List.of(
            "{}",
            "{\"platform\":\"WEB\",\"token\":\"abc\"}",
            "{\"platform\":\"ANDROID\",\"token\":\"\"}",
            "{\"platform\":\"IOS\",\"token\":\"%s\"}".formatted(iphone),
            "{\"platform\":\"IOS\",\"token\":\"../../other/path\",\"environment\":\"SANDBOX\"}")) {
            call(CUSTOMER, customer, body).andExpect(status().isBadRequest());
        }
        mockMvc.perform(put(CUSTOMER + "call-token").contentType(MediaType.APPLICATION_JSON).content(iphone(iphone)))
            .andExpect(status().isUnauthorized());
        assertThat(phonesOf(customerId)).isEmpty();
    }

    private ResultActions call(String path, String authorization, String body) throws Exception {
        return mockMvc.perform(put(path + "call-token").header("Authorization", authorization)
            .contentType(MediaType.APPLICATION_JSON).content(body));
    }

    private void push(String authorization, String token, String platform) throws Exception {
        mockMvc.perform(put(CUSTOMER + "push-token").header("Authorization", authorization)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"token\":\"%s\",\"platform\":\"%s\",\"locale\":\"fr\"}".formatted(token, platform)))
            .andExpect(status().isNoContent());
    }

    private static String iphone(String token) {
        return "{\"platform\":\"IOS\",\"token\":\"%s\",\"environment\":\"SANDBOX\"}".formatted(token);
    }

    private static String android(String token) {
        return "{\"platform\":\"ANDROID\",\"token\":\"%s\"}".formatted(token);
    }

    private List<String> phonesOf(UUID accountId) {
        return jdbc.query("select * from notifications.call_device where account_id = ?",
            (rs, rowNum) -> rs.getString("app") + " " + rs.getString("platform") + " " + rs.getString("apple_environment") + " "
                + rs.getString("token"), accountId);
    }

    private String bearer(UUID accountId, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(accountId, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }
}
