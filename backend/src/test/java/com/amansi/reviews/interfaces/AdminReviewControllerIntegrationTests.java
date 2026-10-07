package com.amansi.reviews.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.testsupport.AdminTokens;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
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

import java.time.Clock;
import java.util.Set;
import java.util.UUID;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class AdminReviewControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String REVIEWS = "/api/v1/admin/reviews";
    private static final String REPORTS = "/api/v1/admin/review-reports";

    @Autowired
    MockMvc mockMvc;

    @Autowired
    RoleRepository roleRepository;

    @Autowired
    AdminUserRepository adminUserRepository;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Autowired
    TokenService tokenService;

    @Autowired
    Clock clock;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    UUID kind;
    UUID rude;
    String moderator;
    String reader;

    @BeforeEach
    void seedReviews() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        kind = seed.review(business, location, UUID.randomUUID(), "Awa T.", 5, "Délicieux");
        rude = seed.review(business, location, UUID.randomUUID(), "Moussa K.", 1, "Insulte");
        var tokens = new AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock);
        moderator = tokens.bearerWith(Set.of(Permission.REVIEW_READ, Permission.REVIEW_MODERATE));
        reader = tokens.bearerWith(Set.of(Permission.REVIEW_READ));
    }

    @Test
    void everyRouteNeedsAnAdminTokenWithTheRightPermission() throws Exception {
        mockMvc.perform(get(REVIEWS)).andExpect(status().isUnauthorized());
        mockMvc.perform(post(REVIEWS + "/" + rude + "/hide").header("Authorization", reader)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"Abusive\"}"))
            .andExpect(status().isForbidden());
        mockMvc.perform(post(REPORTS + "/" + UUID.randomUUID() + "/resolve").header("Authorization", reader)
                .contentType(MediaType.APPLICATION_JSON).content("{\"resolution\":\"DISMISS\"}"))
            .andExpect(status().isForbidden());
    }

    @Test
    void theListShowsEachReviewWithItsRestaurantAndFiltersByStatusAndRating() throws Exception {
        mockMvc.perform(get(REVIEWS).header("Authorization", reader))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(2))
            .andExpect(jsonPath("$.items[0].businessName").value("Chez Awa"));
        mockMvc.perform(get(REVIEWS).param("rating", "1").header("Authorization", reader))
            .andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].reviewerName").value("Moussa K."));
    }

    @Test
    void aModeratorHidesAndRestoresAReviewWithAReason() throws Exception {
        mockMvc.perform(post(REVIEWS + "/" + rude + "/hide").header("Authorization", moderator)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"Abusive language\"}"))
            .andExpect(status().isNoContent());
        mockMvc.perform(get(REVIEWS).param("visibility", "HIDDEN").header("Authorization", reader))
            .andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].hidden").value(true))
            .andExpect(jsonPath("$.items[0].hiddenReason").value("Abusive language"));

        mockMvc.perform(post(REVIEWS + "/" + rude + "/restore").header("Authorization", moderator))
            .andExpect(status().isNoContent());
        mockMvc.perform(get(REVIEWS).param("visibility", "HIDDEN").header("Authorization", reader))
            .andExpect(jsonPath("$.items", hasSize(0)));
    }

    @Test
    void hidingWithoutAReasonIsRefused() throws Exception {
        mockMvc.perform(post(REVIEWS + "/" + rude + "/hide").header("Authorization", moderator)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"  \"}"))
            .andExpect(status().isBadRequest());
    }

    @Test
    void aCustomerReportReachesTheQueueAndAcceptingItHidesTheReview() throws Exception {
        var customer = "Bearer " + tokenService.issueAccessToken(
            UUID.randomUUID(), com.amansi.identityinfrastructure.domain.ActorType.CUSTOMER,
            com.amansi.identityinfrastructure.domain.TokenPurpose.ACCESS, java.time.Duration.ofMinutes(15));
        mockMvc.perform(post("/api/v1/customer/reviews/" + rude + "/report").header("Authorization", customer)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"OFFENSIVE\",\"details\":\"Insults\"}"))
            .andExpect(status().isNoContent());

        var body = mockMvc.perform(get(REPORTS).param("status", "OPEN").header("Authorization", reader))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].reporterType").value("CUSTOMER"))
            .andExpect(jsonPath("$.items[0].reason").value("OFFENSIVE"))
            .andExpect(jsonPath("$.items[0].comment").value("Insulte"))
            .andReturn().getResponse().getContentAsString();
        var reportId = com.jayway.jsonpath.JsonPath.<String>read(body, "$.items[0].id");

        mockMvc.perform(post(REPORTS + "/" + reportId + "/resolve").header("Authorization", moderator)
                .contentType(MediaType.APPLICATION_JSON).content("{\"resolution\":\"HIDE_REVIEW\",\"note\":\"Confirmed\"}"))
            .andExpect(status().isNoContent());

        mockMvc.perform(get(REPORTS).param("status", "OPEN").header("Authorization", reader))
            .andExpect(jsonPath("$.items", hasSize(0)));
        mockMvc.perform(get(REVIEWS).param("visibility", "HIDDEN").header("Authorization", reader))
            .andExpect(jsonPath("$.items", hasSize(1)));
        mockMvc.perform(post(REPORTS + "/" + reportId + "/resolve").header("Authorization", moderator)
                .contentType(MediaType.APPLICATION_JSON).content("{\"resolution\":\"DISMISS\"}"))
            .andExpect(status().isConflict());
    }
}
