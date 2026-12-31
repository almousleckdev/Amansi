package com.amansi.vendormanagement.interfaces;

import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.CategoryQueryService;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.testsupport.InMemoryDocumentStorageConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.RecordingPushSender;
import com.amansi.testsupport.RecordingPushSenderConfiguration;
import com.amansi.testsupport.SentPush;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.testsupport.VendorRegistrationSteps;
import com.amansi.vendormanagement.application.VendorApplicationReviewService;
import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import java.time.Duration;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.awaitility.Awaitility.await;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import({InMemoryDocumentStorageConfiguration.class, RecordingPushSenderConfiguration.class})
class VendorRegistrationDeviceIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String PHONE_NUMBER = "+22370000808";
    private static final String PASSWORD = "Mango#2026x";

    @Autowired MockMvc mockMvc;
    @Autowired RedisTemplate<String, String> redisTemplate;
    @Autowired CategoryQueryService categories;
    @Autowired VendorApplicationReviewService applications;
    @Autowired RecordingPushSender pushes;

    private VendorRegistrationSteps registration;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        pushes.reset();
        new StorefrontSeed(postgres.getJdbcUrl()).reset();
        registration = new VendorRegistrationSteps(mockMvc, redisTemplate, categories);
    }

    private ResultActions register(String device) throws Exception {
        return registration.register(registration.limitedAccess(PHONE_NUMBER), PHONE_NUMBER, PASSWORD, device);
    }

    private String registered(String device) throws Exception {
        return register(device).andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
    }

    private String signIn(String device) throws Exception {
        return registration.postJson("/api/v1/vendor/auth/password/login",
            "{\"phoneNumber\":\"%s\",\"password\":\"%s\",\"device\":\"%s\"}".formatted(PHONE_NUMBER, PASSWORD, device))
            .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
    }

    private ResultActions openWith(String session) throws Exception {
        return mockMvc.perform(get("/api/v1/vendor/staff/me")
            .header("Authorization", "Bearer " + JsonPath.read(session, "$.accessToken")));
    }

    @Test
    void aRestaurantRegisteredOnAPhoneStaysSignedInWhenABrowserSignsIn() throws Exception {
        var phone = registered("PHONE");

        var browser = signIn("BROWSER");

        openWith(phone).andExpect(status().isOk());
        openWith(browser).andExpect(status().isOk());
    }

    @Test
    void anotherPhoneReplacesThePhoneThatRegistered() throws Exception {
        var firstPhone = registered("PHONE");

        signIn("PHONE");

        openWith(firstPhone).andExpect(status().isUnauthorized()).andExpect(jsonPath("$.code").value("SESSION_REPLACED"));
    }

    @Test
    void aRegistrationThatDoesNotSayItsDeviceIsABrowser() throws Exception {
        var panel = registered(null);

        var phone = signIn("PHONE");
        openWith(panel).andExpect(status().isOk());
        signIn("BROWSER");

        openWith(panel).andExpect(status().isUnauthorized());
        openWith(phone).andExpect(status().isOk());
    }

    @Test
    void aNewRestaurantSavesItsAddressAndHearsOnItsPhoneThatItWasAccepted() throws Exception {
        var authorization = "Bearer " + JsonPath.read(registered("PHONE"), "$.accessToken");

        mockMvc.perform(get("/api/v1/vendor/locations").header("Authorization", authorization))
            .andExpect(status().isOk()).andExpect(jsonPath("$").isEmpty());
        mockMvc.perform(post("/api/v1/vendor/locations").header("Authorization", authorization)
            .contentType(MediaType.APPLICATION_JSON).content("""
                {"name":"Badalabougou","address":"Rue 12","city":"Bamako","province":"Bamako",
                 "latitude":12.62,"longitude":-7.98,
                 "openingHours":[{"dayOfWeek":"MONDAY","opensAt":"08:00","closesAt":"22:00"}]}"""))
            .andExpect(status().isCreated());
        mockMvc.perform(put("/api/v1/vendor/devices/push-token").header("Authorization", authorization)
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"token\":\"awa-phone\",\"platform\":\"ANDROID\",\"locale\":\"fr\"}"))
            .andExpect(status().isNoContent());

        var profile = mockMvc.perform(get("/api/v1/vendor/staff/me").header("Authorization", authorization))
            .andReturn().getResponse().getContentAsString();
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_APPROVE)));
        try {
            applications.approve(UUID.fromString(JsonPath.read(profile, "$.businessId")));
        } finally {
            AdminActorContext.clear();
        }

        await().atMost(Duration.ofSeconds(10)).untilAsserted(() ->
            assertThat(pushes.sent()).extracting(SentPush::token).containsExactly("awa-phone"));
    }

    @Test
    void anUnknownDeviceIsRefusedBeforeAnythingIsCreated() throws Exception {
        register("TOASTER").andExpect(status().isBadRequest());

        registered("PHONE");
    }
}
