package com.amansi.storefront.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.time.Duration;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class TableCodesIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String LINK_BASE = "https://naddinaexpress.com/t/";

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    String owner;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        owner = staff(business, "OWNER");
    }

    private String staff(UUID businessId, String role) {
        return "Bearer " + tokenService.issueAccessToken(
            seed.staffAccount(businessId, role), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private String tablesUrl() {
        return "/api/v1/vendor/locations/" + location + "/tables";
    }

    private ResultActions send(MockHttpServletRequestBuilder request, String token, String body) throws Exception {
        return mockMvc.perform(request.header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(body));
    }

    private ResultActions addRange(String token, int first, int last) throws Exception {
        return send(post(tablesUrl() + "/range"), token,
            "{\"first\":%d,\"last\":%d,\"seats\":4,\"area\":\"Terrasse\"}".formatted(first, last));
    }

    private <T> T read(ResultActions answer, String path) throws Exception {
        return JsonPath.read(answer.andReturn().getResponse().getContentAsString(), path);
    }

    private ResultActions scan(String link) throws Exception {
        return mockMvc.perform(get("/api/v1/customer/storefront/tables/" + link.substring(LINK_BASE.length())));
    }

    @Test
    void manyTablesAreAddedAtOnceEachWithItsOwnCodeAndKnownNumbersAreSkipped() throws Exception {
        addRange(owner, 2, 3).andExpect(status().isCreated());
        List<String> before = read(mockMvc.perform(get(tablesUrl()).header("Authorization", owner)), "$[*].link");

        addRange(owner, 1, 5).andExpect(status().isCreated())
            .andExpect(jsonPath("$[*].number", contains(1, 4, 5)))
            .andExpect(jsonPath("$[0].area").value("Terrasse"));

        List<String> after = read(mockMvc.perform(get(tablesUrl()).header("Authorization", owner)), "$[*].link");
        assertThat(after).hasSize(5).doesNotHaveDuplicates().containsAll(before)
            .allMatch(link -> link.matches(LINK_BASE + "[0-9a-f]{24}"));
        addRange(owner, 1, 5).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TABLE_NUMBERS_TAKEN"));
    }

    @Test
    void onlyThoseWhoManageTheRestaurantAddTablesOrReplaceCodes() throws Exception {
        String id = read(addRange(owner, 1, 1), "$[0].id");
        addRange(staff(business, "STAFF"), 2, 3).andExpect(status().isForbidden());
        send(post(tablesUrl() + "/" + id + "/replace-code"), staff(business, "STAFF"), "").andExpect(status().isForbidden());

        var stranger = staff(seed.business("Chez Bakary", "ACTIVE"), "OWNER");
        addRange(stranger, 2, 3).andExpect(status().isNotFound());
        send(post(tablesUrl() + "/" + id + "/replace-code"), stranger, "").andExpect(status().isNotFound());
    }

    @Test
    void aScanWithoutAnAccountGivesTheTableAndItsRestaurant() throws Exception {
        String link = read(addRange(owner, 7, 7), "$[0].link");

        scan(link).andExpect(status().isOk())
            .andExpect(jsonPath("$.number").value(7))
            .andExpect(jsonPath("$.seats").value(4))
            .andExpect(jsonPath("$.location.id").value(location.toString()))
            .andExpect(jsonPath("$.location.business.displayName").value("Chez Awa"));
    }

    @Test
    void aReplacedCodeStopsWorkingAndAChangedTableKeepsItsCode() throws Exception {
        var added = addRange(owner, 1, 2);
        String id = read(added, "$[0].id");
        String first = read(added, "$[0].link");
        String second = read(added, "$[1].link");

        send(put(tablesUrl() + "/" + id), owner, "{\"number\":9,\"seats\":2}")
            .andExpect(status().isOk()).andExpect(jsonPath("$.link").value(first));
        String replaced = read(send(post(tablesUrl() + "/" + id + "/replace-code"), owner, ""), "$.link");

        scan(first).andExpect(status().isNotFound());
        scan(replaced).andExpect(status().isOk()).andExpect(jsonPath("$.number").value(9));
        scan(second).andExpect(status().isOk());
    }

    @Test
    void aTableNoLongerInUseARestaurantThatIsNotPublicAndAnUnknownCodeAnswerTheSame() throws Exception {
        var added = addRange(owner, 1, 2);
        String id = read(added, "$[0].id");
        String link = read(added, "$[0].link");
        send(post(tablesUrl() + "/" + id + "/switch-off"), owner, "").andExpect(status().isOk());
        scan(link).andExpect(status().isNotFound());
        scan(LINK_BASE + "0".repeat(24)).andExpect(status().isNotFound());
        scan(LINK_BASE + "nope").andExpect(status().isNotFound());

        String other = read(added, "$[1].link");
        scan(other).andExpect(status().isOk());
        seed.setBusinessStatus(business, "SUSPENDED");
        scan(other).andExpect(status().isNotFound());
    }
}
