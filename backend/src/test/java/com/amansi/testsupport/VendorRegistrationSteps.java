package com.amansi.testsupport;

import com.amansi.platformadmin.application.CategoryQueryService;
import com.jayway.jsonpath.JsonPath;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

public class VendorRegistrationSteps {

    private final MockMvc mockMvc;
    private final RedisTemplate<String, String> redisTemplate;
    private final CategoryQueryService categories;

    public VendorRegistrationSteps(
            MockMvc mockMvc, RedisTemplate<String, String> redisTemplate, CategoryQueryService categories) {
        this.mockMvc = mockMvc;
        this.redisTemplate = redisTemplate;
        this.categories = categories;
    }

    public ResultActions postJson(String path, String body) throws Exception {
        return mockMvc.perform(post(path).contentType(MediaType.APPLICATION_JSON).content(body));
    }

    public String limitedAccess(String phoneNumber) throws Exception {
        postJson("/api/v1/vendor/auth/otp/request", "{\"phoneNumber\":\"%s\"}".formatted(phoneNumber))
            .andExpect(status().is2xxSuccessful());
        var code = redisTemplate.<String, String>opsForHash().get("otp:VENDOR_STAFF_PHONE_AUTH:" + phoneNumber, "code");
        var answer = postJson("/api/v1/vendor/auth/otp/verify",
            "{\"phoneNumber\":\"%s\",\"code\":\"%s\",\"device\":\"PHONE\"}".formatted(phoneNumber, code))
            .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        return JsonPath.read(answer, "$.onboardingToken");
    }

    public ResultActions register(String limitedAccess, String phoneNumber, String password, String device) throws Exception {
        var request = multipart("/api/v1/vendor/registration")
            .file(picture("certificate")).file(picture("ownerIdFront")).file(picture("ownerIdBack"))
            .param("password", password)
            .param("legalName", "Chez Awa SARL")
            .param("displayName", "Chez Awa")
            .param("businessPhoneNumber", phoneNumber)
            .param("businessEmail", "awa@example.com")
            .param("businessType", "RESTAURANT")
            .param("ownerFullName", "Awa Traore")
            .param("ownerIdDocumentType", "NATIONAL_ID")
            .param("primaryCategoryId", categories.activeTopLevel().getFirst().id().toString());
        if (device != null) {
            request.param("device", device);
        }
        return mockMvc.perform(request.header("Authorization", "Bearer " + limitedAccess));
    }

    private static MockMultipartFile picture(String name) {
        return new MockMultipartFile(name, name + ".jpg", "image/jpeg", new byte[] {1, 2, 3});
    }
}
