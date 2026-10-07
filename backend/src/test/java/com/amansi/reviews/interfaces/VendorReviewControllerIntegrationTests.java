package com.amansi.reviews.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Duration;
import java.util.UUID;

import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class VendorReviewControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String REVIEWS = "/api/v1/vendor/reviews";

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    StorefrontSeed seed;
    UUID business;
    UUID otherBusiness;
    UUID location;
    UUID otherLocation;
    UUID fiveStars;
    UUID oneStar;
    UUID foreign;
    String owner;
    String staff;

    private String tokenOf(UUID account) {
        return "Bearer " + tokenService.issueAccessToken(account, ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void seedReviews() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        otherBusiness = seed.business("Chez Bakary", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        otherLocation = seed.location(otherBusiness, "Bakary ACI", 12.6392, -8.0029, "OPEN", 10000);
        fiveStars = seed.review(business, location, UUID.randomUUID(), "Awa T.", 5, "Délicieux");
        oneStar = seed.review(business, location, UUID.randomUUID(), "Moussa K.", 1, "Trop long");
        foreign = seed.review(otherBusiness, otherLocation, UUID.randomUUID(), "Kadi S.", 4, "Bien");
        owner = tokenOf(seed.staffAccount(business, "OWNER"));
        staff = tokenOf(seed.staffAccount(business, "STAFF"));
    }

    private String reply(String body) {
        return "{\"body\":\"%s\"}".formatted(body);
    }

    @Test
    void theOwnerSeesOnlyTheirOwnReviewsWithTheSummaryAndTheLocationName() throws Exception {
        mockMvc.perform(get(REVIEWS).header("Authorization", owner))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.reviews.total").value(2))
            .andExpect(jsonPath("$.reviews.items", hasSize(2)))
            .andExpect(jsonPath("$.reviews.items[0].locationName").value("Awa Hamdallaye"))
            .andExpect(jsonPath("$.summary.count").value(2))
            .andExpect(jsonPath("$.summary.average").value(3.0));
    }

    @Test
    void theListFiltersByRatingAndByWhetherItWasAnswered() throws Exception {
        mockMvc.perform(put(REVIEWS + "/" + fiveStars + "/reply").header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(reply("Merci Awa !")))
            .andExpect(status().isOk());

        mockMvc.perform(get(REVIEWS).param("rating", "1").header("Authorization", owner))
            .andExpect(jsonPath("$.reviews.items", hasSize(1)))
            .andExpect(jsonPath("$.reviews.items[0].reviewerName").value("Moussa K."));
        mockMvc.perform(get(REVIEWS).param("answered", "false").header("Authorization", owner))
            .andExpect(jsonPath("$.reviews.items", hasSize(1)))
            .andExpect(jsonPath("$.reviews.items[0].reply").value(nullValue()));
        mockMvc.perform(get(REVIEWS).param("answered", "true").header("Authorization", owner))
            .andExpect(jsonPath("$.reviews.items[0].reply.body").value("Merci Awa !"));
    }

    @Test
    void aReplyCanBeWrittenThenEditedAndCustomersSeeIt() throws Exception {
        mockMvc.perform(put(REVIEWS + "/" + oneStar + "/reply").header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(reply("  Désolé pour l'attente  ")))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.body").value("Désolé pour l'attente"));
        mockMvc.perform(put(REVIEWS + "/" + oneStar + "/reply").header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(reply("Nous avons renforcé l'équipe")))
            .andExpect(status().isOk());

        var customer = "Bearer " + tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/reviews").header("Authorization", customer))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.reviews.items[?(@.reviewerName == 'Moussa K.')].reply.body").value("Nous avons renforcé l'équipe"));
    }

    @Test
    void aBlankOrTooLongReplyIsRefused() throws Exception {
        mockMvc.perform(put(REVIEWS + "/" + oneStar + "/reply").header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(reply("   ")))
            .andExpect(status().isBadRequest());
        mockMvc.perform(put(REVIEWS + "/" + oneStar + "/reply").header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(reply("x".repeat(1001))))
            .andExpect(status().isBadRequest());
    }

    @Test
    void aRestaurantCannotAnswerOrReportAnotherRestaurantsReview() throws Exception {
        mockMvc.perform(put(REVIEWS + "/" + foreign + "/reply").header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(reply("Merci")))
            .andExpect(status().isNotFound());
        mockMvc.perform(post(REVIEWS + "/" + foreign + "/report").header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"SPAM\"}"))
            .andExpect(status().isNotFound());
    }

    @Test
    void staffCanReadTheReviewsButNotAnswerOrReportThem() throws Exception {
        mockMvc.perform(get(REVIEWS).header("Authorization", staff)).andExpect(status().isOk());
        mockMvc.perform(put(REVIEWS + "/" + oneStar + "/reply").header("Authorization", staff)
                .contentType(MediaType.APPLICATION_JSON).content(reply("Merci")))
            .andExpect(status().isForbidden());
        mockMvc.perform(post(REVIEWS + "/" + oneStar + "/report").header("Authorization", staff)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"SPAM\"}"))
            .andExpect(status().isForbidden());
    }

    @Test
    void aRestaurantCanReportAReviewOnceAndSeesItWasReported() throws Exception {
        mockMvc.perform(post(REVIEWS + "/" + oneStar + "/report").header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"FAKE\",\"details\":\"Never ordered\"}"))
            .andExpect(status().isNoContent());
        mockMvc.perform(post(REVIEWS + "/" + oneStar + "/report").header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"FAKE\"}"))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("ALREADY_REPORTED"));

        mockMvc.perform(get(REVIEWS).param("rating", "1").header("Authorization", owner))
            .andExpect(jsonPath("$.reviews.items[0].reportedByYou").value(true));
    }

    @Test
    void aReviewHiddenByAnAdminStaysListedAsRemovedAndCannotBeAnswered() throws Exception {
        new JdbcTemplate(new DriverManagerDataSource(postgres.getJdbcUrl(), "postgres", "postgres")).update(
            "update reviews.review set hidden_at = now(), hidden_reason = 'Abusive' where id = ?", oneStar);

        mockMvc.perform(get(REVIEWS).param("rating", "1").header("Authorization", owner))
            .andExpect(jsonPath("$.reviews.items[0].hidden").value(true));
        mockMvc.perform(put(REVIEWS + "/" + oneStar + "/reply").header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(reply("Merci")))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("REVIEW_HIDDEN"));
        mockMvc.perform(get(REVIEWS).header("Authorization", owner))
            .andExpect(jsonPath("$.summary.count").value(1));
    }

    @Test
    void anAnonymousCallerIsRefused() throws Exception {
        mockMvc.perform(get(REVIEWS)).andExpect(status().isUnauthorized());
    }
}
