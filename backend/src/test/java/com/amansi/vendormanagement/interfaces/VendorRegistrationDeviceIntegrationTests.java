package com.amansi.vendormanagement.interfaces;

import com.amansi.platformadmin.application.CategoryQueryService;
import com.amansi.testsupport.InMemoryDocumentStorageConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(InMemoryDocumentStorageConfiguration.class)
class VendorRegistrationDeviceIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String PHONE_NUMBER = "+22370000808";
    private static final String PASSWORD = "Mango#2026x";

    @Autowired MockMvc mockMvc;
    @Autowired RedisTemplate<String, String> redisTemplate;
    @Autowired CategoryQueryService categories;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        new StorefrontSeed(postgres.getJdbcUrl()).reset();
    }

    private ResultActions postJson(String path, String body) throws Exception {
        return mockMvc.perform(post(path).contentType(MediaType.APPLICATION_JSON).content(body));
    }

    private String onboardingToken() throws Exception {
        postJson("/api/v1/vendor/auth/otp/request", "{\"phoneNumber\":\"%s\"}".formatted(PHONE_NUMBER))
            .andExpect(status().is2xxSuccessful());
        var code = redisTemplate.<String, String>opsForHash().get("otp:VENDOR_STAFF_PHONE_AUTH:" + PHONE_NUMBER, "code");
        var answer = postJson("/api/v1/vendor/auth/otp/verify",
            "{\"phoneNumber\":\"%s\",\"code\":\"%s\",\"device\":\"PHONE\"}".formatted(PHONE_NUMBER, code))
            .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        return JsonPath.read(answer, "$.onboardingToken");
    }

    private static MockMultipartFile picture(String name) {
        return new MockMultipartFile(name, name + ".jpg", "image/jpeg", new byte[] {1, 2, 3});
    }

    private ResultActions register(String device) throws Exception {
        var request = multipart("/api/v1/vendor/registration")
            .file(picture("certificate")).file(picture("ownerIdFront")).file(picture("ownerIdBack"))
            .param("password", PASSWORD)
            .param("legalName", "Chez Awa SARL")
            .param("displayName", "Chez Awa")
            .param("businessPhoneNumber", PHONE_NUMBER)
            .param("businessEmail", "awa@example.com")
            .param("businessType", "RESTAURANT")
            .param("ownerFullName", "Awa Traore")
            .param("ownerIdDocumentType", "NATIONAL_ID")
            .param("primaryCategoryId", categories.activeTopLevel().getFirst().id().toString());
        if (device != null) {
            request.param("device", device);
        }
        return mockMvc.perform(request.header("Authorization", "Bearer " + onboardingToken()));
    }

    private String registered(String device) throws Exception {
        return register(device).andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
    }

    private String signIn(String device) throws Exception {
        return postJson("/api/v1/vendor/auth/password/login",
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
    void anUnknownDeviceIsRefusedBeforeAnythingIsCreated() throws Exception {
        register("TOASTER").andExpect(status().isBadRequest());

        registered("PHONE");
    }
}
