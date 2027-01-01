package com.amansi.storefront.interfaces;

import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.testsupport.AdminTokens;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class CampaignAndFeastIntegrationTests extends PromotionStorefrontSupport {

    private static final String FEASTS = "/api/v1/admin/feasts";
    private static final String CAMPAIGNS = "/api/v1/admin/campaigns";
    private static final String SETTINGS = "/api/v1/admin/promotion-settings";

    @Autowired
    RoleRepository roles;

    @Autowired
    AdminUserRepository admins;

    @Autowired
    PasswordEncoder passwords;

    @Autowired
    Clock clock;

    String manager;
    String reader;
    UUID newYear;

    @BeforeEach
    void signIn() {
        var tokens = new AdminTokens(roles, admins, passwords, tokenService, clock);
        manager = tokens.bearerWith(Set.of(Permission.PROMOTION_READ, Permission.PROMOTION_MANAGE));
        reader = tokens.bearerWith(Set.of(Permission.PROMOTION_READ));
        newYear = seed.feast("NEW_YEAR");
    }

    private ResultActions send(MockHttpServletRequestBuilder request, String token, Object body) throws Exception {
        return mockMvc.perform(request.header("Authorization", token)
            .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body)));
    }

    private Map<String, Object> campaign(String headline, UUID feast) {
        var body = new LinkedHashMap<String, Object>();
        body.put("name", "Nouvel An");
        body.put("headline", headline);
        body.put("feastId", feast);
        body.put("validFrom", Instant.now().minus(Duration.ofDays(1)).toString());
        body.put("validUntil", Instant.now().plus(Duration.ofDays(3)).toString());
        return body;
    }

    private String idOf(ResultActions result) throws Exception {
        return json.readTree(result.andExpect(status().isCreated()).andReturn().getResponse().getContentAsString()).get("id").asText();
    }

    private Map<String, Object> feastOffer(String selection, UUID... items) {
        var body = percentOff(2_000, selection, items);
        body.put("occasion", "FEAST");
        body.put("feastId", newYear);
        return body;
    }

    @Test
    void noFeastHasADateUntilAnAdminConfirmsIt() throws Exception {
        mockMvc.perform(get(FEASTS).header("Authorization", reader))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(6)))
            .andExpect(jsonPath("$[?(@.code=='RAMADAN')].startsOn").value(hasItem((Object) null)));

        send(put(FEASTS + "/" + newYear), manager, Map.of("name", "Nouvel An", "startsOn", "2099-12-28", "endsOn", "2100-01-03"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.startsOn").value("2099-12-28"));

        var owner = ownerOf(awa);
        mockMvc.perform(get("/api/v1/vendor/feasts").header("Authorization", owner))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[0].code").value("NEW_YEAR"))
            .andExpect(jsonPath("$[0].endsOn").value("2100-01-03"));
        assertThat(seed.auditEntries("FEAST_CHANGED", newYear)).isEqualTo(1);
    }

    @Test
    void aFinishedFeastIsNoLongerProposedToRestaurants() throws Exception {
        var ended = LocalDate.now().minusDays(2).toString();
        send(put(FEASTS + "/" + newYear), manager, Map.of("name", "Nouvel An", "startsOn", ended, "endsOn", ended)).andExpect(status().isOk());

        mockMvc.perform(get("/api/v1/vendor/feasts").header("Authorization", ownerOf(awa)))
            .andExpect(jsonPath("$[?(@.code=='NEW_YEAR')]").isEmpty());
    }

    @Test
    void aFeastNeedsBothDatesInOrderAndTheRightPermission() throws Exception {
        send(put(FEASTS + "/" + newYear), manager, Map.of("name", "Nouvel An", "startsOn", "2099-12-28")).andExpect(status().isBadRequest());
        send(put(FEASTS + "/" + newYear), manager, Map.of("name", "Nouvel An", "startsOn", "2099-12-28", "endsOn", "2099-12-01"))
            .andExpect(status().isBadRequest());
        send(put(FEASTS + "/" + newYear), reader, Map.of("name", "Nouvel An")).andExpect(status().isForbidden());
        mockMvc.perform(get(FEASTS)).andExpect(status().isUnauthorized());
    }

    @Test
    void anAdminAddsAFestivalOfTheirOwn() throws Exception {
        var id = idOf(send(post(FEASTS), manager, Map.of("name", "Festival sur le Niger")));

        mockMvc.perform(get(FEASTS).header("Authorization", reader)).andExpect(jsonPath("$[*].name", hasItem("Festival sur le Niger")));
        assertThat(seed.auditEntries("FEAST_ADDED", UUID.fromString(id))).isEqualTo(1);
    }

    @Test
    void theBannerShowsTheRestaurantsThatTakePart() throws Exception {
        publish(awa, feastOffer("DISHES", fish));
        var bakary = seed.business("Chez Bakary", "ACTIVE");
        alwaysOpen(bakary, "Bakary ACI", 12.6400);
        publish(bakary, feastOffer("MENU"));
        var outsider = seed.business("Sans fête", "ACTIVE");
        alwaysOpen(outsider, "Sans fête", 12.6400);
        publish(outsider, percentOff(2_000, "DISHES", seed.product(outsider, category, "Pizza", 4000, "ACTIVE")));
        idOf(send(post(CAMPAIGNS), manager, campaign("Bonne année 2027", newYear)));

        nearby("/campaigns")
            .andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(1)))
            .andExpect(jsonPath("$[0].headline").value("Bonne année 2027"))
            .andExpect(jsonPath("$[0].restaurantCount").value(2))
            .andExpect(jsonPath("$[0].dishes[*].name", contains("Capitaine braisé")))
            .andExpect(jsonPath("$[0].wholeMenus[*].restaurant.name", contains("Chez Bakary")))
            .andExpect(jsonPath("$[0].wholeMenus[0].value").value(2000));
    }

    @Test
    void aCampaignWithoutAnyRestaurantNearbyHasNoBanner() throws Exception {
        idOf(send(post(CAMPAIGNS), manager, campaign("Bonne année 2027", newYear)));

        nearby("/campaigns").andExpect(jsonPath("$", hasSize(0)));
    }

    @Test
    void aPausedCampaignTakesItsBannerDown() throws Exception {
        publish(awa, feastOffer("DISHES", fish));
        var id = idOf(send(post(CAMPAIGNS), manager, campaign("Bonne année 2027", newYear)));
        mockMvc.perform(post(CAMPAIGNS + "/" + id + "/pause").header("Authorization", manager)).andExpect(status().isOk());

        nearby("/campaigns").andExpect(jsonPath("$", hasSize(0)));
    }

    @Test
    void anAdminChangesACampaignAndTheChangeIsRecorded() throws Exception {
        var id = idOf(send(post(CAMPAIGNS), manager, campaign(null, null)));
        var changed = campaign("Bonne année 2027", newYear);
        changed.put("budget", 300_000);

        send(put(CAMPAIGNS + "/" + id), reader, changed).andExpect(status().isForbidden());
        send(put(CAMPAIGNS + "/" + id), manager, changed)
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.headline").value("Bonne année 2027"))
            .andExpect(jsonPath("$.feastId").value(newYear.toString()))
            .andExpect(jsonPath("$.budget").value(300_000));
        assertThat(seed.auditEntries("CAMPAIGN_CHANGED", UUID.fromString(id))).isEqualTo(1);

        mockMvc.perform(post(CAMPAIGNS + "/" + id + "/end").header("Authorization", manager)).andExpect(status().isOk());
        send(put(CAMPAIGNS + "/" + id), manager, changed).andExpect(status().isConflict());
    }

    @Test
    void aBannerNeedsAFeastAndOnlyNaddinaHasBanners() throws Exception {
        send(post(CAMPAIGNS), manager, campaign("Bonne année 2027", null)).andExpect(status().isBadRequest());
        send(post(CAMPAIGNS), manager, campaign("Bonne année 2027", UUID.randomUUID())).andExpect(status().isNotFound());
        var owner = ownerOf(awa);
        send(post("/api/v1/vendor/campaigns"), owner, campaign("Ma bannière", newYear))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.headline").doesNotExist());
    }

    @Test
    void anAdminCannotRewriteTheCampaignOfARestaurant() throws Exception {
        var owner = ownerOf(awa);
        var theirs = idOf(send(post("/api/v1/vendor/campaigns"), owner, campaign(null, null)));

        send(put(CAMPAIGNS + "/" + theirs), manager, campaign(null, null)).andExpect(status().isNotFound());
    }

    @Test
    void theOverviewAddsUpTheRunningCampaigns() throws Exception {
        publish(awa, feastOffer("DISHES", fish));
        var withBudget = campaign("Bonne année 2027", newYear);
        withBudget.put("budget", 300_000);
        idOf(send(post(CAMPAIGNS), manager, withBudget));
        var ended = idOf(send(post(CAMPAIGNS), manager, withBudget));
        mockMvc.perform(post(CAMPAIGNS + "/" + ended + "/end").header("Authorization", manager)).andExpect(status().isOk());

        mockMvc.perform(get(CAMPAIGNS + "/overview").header("Authorization", reader))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.running").value(1))
            .andExpect(jsonPath("$.budget").value(300_000))
            .andExpect(jsonPath("$.amountGiven").value(0))
            .andExpect(jsonPath("$.restaurants").value(1));
    }

    @Test
    void aRestaurantOnlyNamesAFeastThatExistsAndForThatOccasion() throws Exception {
        var owner = ownerOf(awa);
        var unknown = feastOffer("DISHES", fish);
        unknown.put("feastId", UUID.randomUUID());
        send(post("/api/v1/vendor/promotions"), owner, unknown).andExpect(status().isNotFound());
        var wrong = feastOffer("DISHES", fish);
        wrong.put("occasion", "OPENING");
        send(post("/api/v1/vendor/promotions"), owner, wrong).andExpect(status().isBadRequest());
    }

    @Test
    void onlyAnAdminSetsTheLowPriceAmount() throws Exception {
        send(put(SETTINGS), reader, Map.of("lowPriceLimit", 2500)).andExpect(status().isForbidden());
        send(put(SETTINGS), manager, Map.of("lowPriceLimit", 0)).andExpect(status().isBadRequest());
        send(put(SETTINGS), manager, Map.of("lowPriceLimit", 2500)).andExpect(status().isOk());

        mockMvc.perform(get(SETTINGS).header("Authorization", reader)).andExpect(jsonPath("$.lowPriceLimit").value(2500));
        assertThat(jdbc.queryForObject(
            "select count(*) from platformadmin.audit_log where action = 'PROMOTION_SETTINGS_CHANGED' and metadata like '%2500%'", Long.class))
            .isPositive();
    }
}
