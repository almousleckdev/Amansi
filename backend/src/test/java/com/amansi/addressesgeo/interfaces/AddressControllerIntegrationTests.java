package com.amansi.addressesgeo.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.time.Duration;
import java.util.UUID;
import java.util.regex.Pattern;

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
class AddressControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String BASE = "/api/v1/customer/addresses";
    private static final Pattern ID = Pattern.compile("\"id\"\\s*:\\s*\"([0-9a-f-]{36})\"");

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    String customerToken;
    String otherCustomerToken;

    private String tokenFor(ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(UUID.randomUUID(), type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void tokens() {
        customerToken = tokenFor(ActorType.CUSTOMER);
        otherCustomerToken = tokenFor(ActorType.CUSTOMER);
    }

    private static String body(String label, String latitude, String longitude, String landmark, String note) {
        return """
            {"label":"%s","latitude":%s,"longitude":%s,"landmark":"%s","recipientName":"Awa Traore",\
            "recipientPhone":"+22370000000"%s}
            """.formatted(label, latitude, longitude, landmark, note == null ? "" : ",\"deliveryNote\":\"" + note + "\"");
    }

    private static String valid(String label) {
        return body(label, "12.6392", "-8.0029", "blue gate near Total station", null);
    }

    private String create(String token, String json) throws Exception {
        MvcResult result = mockMvc.perform(post(BASE).header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content(json))
            .andExpect(status().isCreated())
            .andReturn();
        var matcher = ID.matcher(result.getResponse().getContentAsString());
        assertThat(matcher.find()).isTrue();
        return matcher.group(1);
    }

    @Test
    void everyEndpointRequiresACustomerToken() throws Exception {
        var vendorToken = tokenFor(ActorType.VENDOR_STAFF);
        var id = UUID.randomUUID();

        mockMvc.perform(get(BASE)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE).header("Authorization", vendorToken)).andExpect(status().isUnauthorized());
        mockMvc.perform(post(BASE).contentType(MediaType.APPLICATION_JSON).content(valid("Home")))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE + "/" + id)).andExpect(status().isUnauthorized());
        mockMvc.perform(put(BASE + "/" + id).contentType(MediaType.APPLICATION_JSON).content(valid("Home")))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(post(BASE + "/" + id + "/default")).andExpect(status().isUnauthorized());
        mockMvc.perform(delete(BASE + "/" + id)).andExpect(status().isUnauthorized());
    }

    @Test
    void createReturns201WithTheAddressAndMakesTheFirstOneTheDefault() throws Exception {
        mockMvc.perform(post(BASE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(body("Home", "12.6392", "-8.0029", "blue gate near Total station", "call on arrival")))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.label").value("Home"))
            .andExpect(jsonPath("$.latitude").value(12.6392))
            .andExpect(jsonPath("$.longitude").value(-8.0029))
            .andExpect(jsonPath("$.landmark").value("blue gate near Total station"))
            .andExpect(jsonPath("$.deliveryNote").value("call on arrival"))
            .andExpect(jsonPath("$.recipientName").value("Awa Traore"))
            .andExpect(jsonPath("$.recipientPhone").value("+22370000000"))
            .andExpect(jsonPath("$.isDefault").value(true))
            .andExpect(jsonPath("$.createdAt").exists())
            .andExpect(jsonPath("$.updatedAt").exists())
            .andExpect(jsonPath("$.customerId").doesNotExist());
    }

    @Test
    void listIsDefaultFirstThenMostRecentlyUpdated() throws Exception {
        create(customerToken, valid("Home"));
        create(customerToken, valid("Work"));
        create(customerToken, valid("Gym"));

        mockMvc.perform(get(BASE).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.length()").value(3))
            .andExpect(jsonPath("$[0].label").value("Home"))
            .andExpect(jsonPath("$[0].isDefault").value(true))
            .andExpect(jsonPath("$[1].label").value("Gym"))
            .andExpect(jsonPath("$[2].label").value("Work"));
    }

    @Test
    void getReturnsTheAddress() throws Exception {
        var id = create(customerToken, valid("Home"));

        mockMvc.perform(get(BASE + "/" + id).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.id").value(id))
            .andExpect(jsonPath("$.label").value("Home"));
    }

    @Test
    void putReplacesTheDetailsButNeverTheDefaultFlag() throws Exception {
        var home = create(customerToken, valid("Home"));
        var work = create(customerToken, valid("Work"));

        mockMvc.perform(put(BASE + "/" + work).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"label":"Office","latitude":12.7,"longitude":-8.1,"landmark":"green door","deliveryNote":"ring twice",\
                    "recipientName":"Awa Traore","recipientPhone":"+22370000000","isDefault":true}
                    """))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.label").value("Office"))
            .andExpect(jsonPath("$.latitude").value(12.7))
            .andExpect(jsonPath("$.landmark").value("green door"))
            .andExpect(jsonPath("$.isDefault").value(false));

        mockMvc.perform(get(BASE + "/" + home).header("Authorization", customerToken))
            .andExpect(jsonPath("$.isDefault").value(true));
    }

    @Test
    void postDefaultMakesTheAddressTheOnlyDefault() throws Exception {
        var home = create(customerToken, valid("Home"));
        var work = create(customerToken, valid("Work"));

        mockMvc.perform(post(BASE + "/" + work + "/default").header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.isDefault").value(true));

        mockMvc.perform(get(BASE + "/" + home).header("Authorization", customerToken))
            .andExpect(jsonPath("$.isDefault").value(false));
    }

    @Test
    void deleteReturns204AndPromotesTheNextAddress() throws Exception {
        var home = create(customerToken, valid("Home"));
        var work = create(customerToken, valid("Work"));

        mockMvc.perform(delete(BASE + "/" + home).header("Authorization", customerToken))
            .andExpect(status().isNoContent());

        mockMvc.perform(get(BASE + "/" + home).header("Authorization", customerToken)).andExpect(status().isNotFound());
        mockMvc.perform(get(BASE + "/" + work).header("Authorization", customerToken))
            .andExpect(jsonPath("$.isDefault").value(true));
    }

    @Test
    void anotherCustomerGetsTheSame404ForEveryOperationAsForAMissingAddress() throws Exception {
        var mine = create(customerToken, valid("Home"));
        var missing = UUID.randomUUID().toString();

        for (var id : new String[] {mine, missing}) {
            mockMvc.perform(get(BASE + "/" + id).header("Authorization", otherCustomerToken))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
            mockMvc.perform(put(BASE + "/" + id).header("Authorization", otherCustomerToken)
                    .contentType(MediaType.APPLICATION_JSON).content(valid("Hijack")))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
            mockMvc.perform(post(BASE + "/" + id + "/default").header("Authorization", otherCustomerToken))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
            mockMvc.perform(delete(BASE + "/" + id).header("Authorization", otherCustomerToken))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
        }

        mockMvc.perform(get(BASE).header("Authorization", otherCustomerToken))
            .andExpect(jsonPath("$.length()").value(0));
        mockMvc.perform(get(BASE + "/" + mine).header("Authorization", customerToken))
            .andExpect(status().isOk()).andExpect(jsonPath("$.label").value("Home"));
    }

    @Test
    void aCustomerIdInTheBodyIsIgnored() throws Exception {
        var victim = UUID.randomUUID();
        var json = """
            {"label":"Home","latitude":12.6,"longitude":-8.0,"landmark":"blue gate","recipientName":"Awa Traore",\
            "recipientPhone":"+22370000000","customerId":"%s"}
            """.formatted(victim);

        var id = create(customerToken, json);

        mockMvc.perform(get(BASE + "/" + id).header("Authorization", customerToken)).andExpect(status().isOk());
        mockMvc.perform(get(BASE + "/" + id).header("Authorization", otherCustomerToken)).andExpect(status().isNotFound());
    }

    @Test
    void anIsDefaultValueInACreateBodyDoesNotForceTheDefault() throws Exception {
        create(customerToken, valid("Home"));
        var json = """
            {"label":"Work","latitude":12.6,"longitude":-8.0,"landmark":"blue gate","recipientName":"Awa Traore",\
            "recipientPhone":"+22370000000","isDefault":true}
            """;

        mockMvc.perform(post(BASE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(json))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.isDefault").value(false));
    }

    @Test
    void invalidBodiesAreBadRequests() throws Exception {
        var bad = new String[] {
            body("", "12.6", "-8.0", "blue gate", null),
            body("   ", "12.6", "-8.0", "blue gate", null),
            body("x".repeat(51), "12.6", "-8.0", "blue gate", null),
            body("Home", "12.6", "-8.0", "ab", null),
            body("Home", "12.6", "-8.0", "x".repeat(201), null),
            body("Home", "12.6", "-8.0", "blue gate", "x".repeat(201)),
            body("Home", "91", "-8.0", "blue gate", null),
            body("Home", "12.6", "181", "blue gate", null),
            """
            {"label":"Home","longitude":-8.0,"landmark":"blue gate"}
            """,
            """
            {"label":"Home","latitude":12.6,"landmark":"blue gate"}
            """,
            """
            {"latitude":12.6,"longitude":-8.0,"landmark":"blue gate"}
            """,
            """
            {"label":"Home","latitude":"abc","longitude":-8.0,"landmark":"blue gate"}
            """,
            "{not json"
        };

        for (var json : bad) {
            mockMvc.perform(post(BASE).header("Authorization", customerToken)
                    .contentType(MediaType.APPLICATION_JSON).content(json))
                .andExpect(status().isBadRequest());
        }
        mockMvc.perform(get(BASE).header("Authorization", customerToken)).andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    void aMissingRequestBodyIsABadRequestThatDoesNotEchoInput() throws Exception {
        mockMvc.perform(post(BASE).header("Authorization", customerToken).contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.code").value("INVALID_REQUEST"));

        mockMvc.perform(post(BASE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{\"label\":\"secret-marker\",\"latitude\":\"abc\"}"))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.detail").value(org.hamcrest.Matchers.not(org.hamcrest.Matchers.containsString("secret-marker"))));
    }

    @Test
    void anInvalidUpdateIsABadRequestAndChangesNothing() throws Exception {
        var id = create(customerToken, valid("Home"));

        mockMvc.perform(put(BASE + "/" + id).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(body("", "12.6", "-8.0", "blue gate", null)))
            .andExpect(status().isBadRequest());

        mockMvc.perform(get(BASE + "/" + id).header("Authorization", customerToken))
            .andExpect(jsonPath("$.label").value("Home"));
    }

    @Test
    void theEleventhAddressIsAConflictWithCodeConflict() throws Exception {
        for (int i = 1; i <= 10; i++) {
            create(customerToken, valid("Place " + i));
        }

        mockMvc.perform(post(BASE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(valid("Place 11")))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("CONFLICT"));

        mockMvc.perform(get(BASE).header("Authorization", customerToken))
            .andExpect(jsonPath("$.length()").value(10));
    }

    @Test
    void theRecipientGenderIsOptionalAndComesBackInTheAddress() throws Exception {
        var withGender = valid("Home").replace("\"recipientPhone\"", "\"recipientGender\":\"FEMALE\",\"recipientPhone\"");

        mockMvc.perform(post(BASE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(withGender))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.recipientGender").value("FEMALE"));
        mockMvc.perform(post(BASE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(valid("Work")))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.recipientGender").doesNotExist());
    }

    @Test
    void anUnknownGenderIsABadRequest() throws Exception {
        var unknown = valid("Home").replace("\"recipientPhone\"", "\"recipientGender\":\"OTHER\",\"recipientPhone\"");

        mockMvc.perform(post(BASE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(unknown))
            .andExpect(status().isBadRequest());
    }
}
