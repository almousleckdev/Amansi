package com.amansi.promotions.interfaces;

import com.amansi.testsupport.AccountInbox;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.testsupport.AdminTokens;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import tools.jackson.databind.ObjectMapper;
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
import java.time.Duration;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class PromotionControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String ADMIN_PROMOTIONS = "/api/v1/admin/promotions";
    private static final String ADMIN_COUPONS = "/api/v1/admin/coupons";
    private static final String VENDOR_PROMOTIONS = "/api/v1/vendor/promotions";
    private static final String VENDOR_COUPONS = "/api/v1/vendor/coupons";

    @Autowired
    MockMvc mockMvc;

    @Autowired
    ObjectMapper json;

    @Autowired
    RoleRepository roleRepository;

    @Autowired
    AdminUserRepository adminUserRepository;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Autowired
    TokenService tokenService;

    @Autowired
    AccountNotificationService notifications;

    @Autowired
    Clock clock;

    UUID business;
    UUID otherBusiness;
    UUID location;
    UUID otherLocation;
    String manager;
    String reader;
    String owner;
    String staff;
    String otherOwner;
    String customer;

    private String vendorToken(UUID account) {
        return "Bearer " + tokenService.issueAccessToken(account, ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void seed() {
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        otherBusiness = seed.business("Chez Bakary", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        otherLocation = seed.location(otherBusiness, "Bakary ACI", 12.6392, -8.0029, "OPEN", 10000);
        var tokens = new AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock);
        manager = tokens.bearerWith(Set.of(Permission.PROMOTION_READ, Permission.PROMOTION_MANAGE, Permission.PROMOTION_APPROVE));
        reader = tokens.bearerWith(Set.of(Permission.PROMOTION_READ));
        owner = vendorToken(seed.staffAccount(business, "OWNER"));
        staff = vendorToken(seed.staffAccount(business, "STAFF"));
        otherOwner = vendorToken(seed.staffAccount(otherBusiness, "OWNER"));
        customer = "Bearer " + tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private Map<String, Object> promotion(String name, String kind, long value) {
        var body = new LinkedHashMap<String, Object>();
        body.put("name", name);
        body.put("target", "FOOD");
        body.put("kind", kind);
        body.put("value", value);
        body.put("perCustomerLimit", 1);
        body.put("validFrom", Instant.now().minus(Duration.ofDays(1)).toString());
        body.put("validUntil", Instant.now().plus(Duration.ofDays(30)).toString());
        return body;
    }

    private String create(String path, String token, Object body) throws Exception {
        var response = mockMvc.perform(post(path).header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body)))
            .andExpect(status().isCreated())
            .andReturn().getResponse().getContentAsString();
        return json.readTree(response).get("id").asText();
    }

    private void act(String path, String token, int expected) throws Exception {
        mockMvc.perform(post(path).header("Authorization", token)).andExpect(status().is(expected));
    }

    @Test
    void everyAdminRouteNeedsTheRightPermission() throws Exception {
        mockMvc.perform(get(ADMIN_PROMOTIONS)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(ADMIN_PROMOTIONS).header("Authorization", reader)).andExpect(status().isOk());
        mockMvc.perform(post(ADMIN_PROMOTIONS).header("Authorization", reader)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(promotion("Nope", "FIXED", 500))))
            .andExpect(status().isForbidden());
        act(ADMIN_PROMOTIONS + "/" + UUID.randomUUID() + "/approve", reader, 403);
    }

    @Test
    void anAdminCreatesActivatesAndPausesAPromotionAndCustomersSeeItWhileItIsLive() throws Exception {
        var id = create(ADMIN_PROMOTIONS, manager, promotion("Free week", "PERCENTAGE", 1_000));
        mockMvc.perform(get("/api/v1/customer/promotions/active").param("locationId", location.toString()).header("Authorization", customer))
            .andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(0)));

        act(ADMIN_PROMOTIONS + "/" + id + "/activate", manager, 200);
        mockMvc.perform(get("/api/v1/customer/promotions/active").param("locationId", location.toString()).header("Authorization", customer))
            .andExpect(jsonPath("$", hasSize(1))).andExpect(jsonPath("$[0].name").value("Free week"))
            .andExpect(jsonPath("$[0].value").value(1000));

        act(ADMIN_PROMOTIONS + "/" + id + "/pause", manager, 200);
        mockMvc.perform(get("/api/v1/customer/promotions/active").param("locationId", location.toString()).header("Authorization", customer))
            .andExpect(jsonPath("$", hasSize(0)));
        act(ADMIN_PROMOTIONS + "/" + id + "/activate", manager, 409);
    }

    @Test
    void aPlatformOfferThatChargesARestaurantIsRefusedUntilConsentExists() throws Exception {
        var body = promotion("Shared cost", "FIXED", 500);
        body.put("funding", "VENDOR");

        mockMvc.perform(post(ADMIN_PROMOTIONS).header("Authorization", manager)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body)))
            .andExpect(status().isUnprocessableEntity());
    }

    @Test
    void aSmallRestaurantPromotionIsLiveAtOnceAndOnlyThatRestaurantSeesIt() throws Exception {
        var id = create(VENDOR_PROMOTIONS, owner, promotion("Lunch -10%", "PERCENTAGE", 1_000));

        act(VENDOR_PROMOTIONS + "/" + id + "/submit", owner, 200);

        mockMvc.perform(get(VENDOR_PROMOTIONS).header("Authorization", owner))
            .andExpect(jsonPath("$.items", hasSize(1))).andExpect(jsonPath("$.items[0].status").value("ACTIVE"))
            .andExpect(jsonPath("$.items[0].funding").value("VENDOR"));
        mockMvc.perform(get(VENDOR_PROMOTIONS).header("Authorization", otherOwner))
            .andExpect(jsonPath("$.items", hasSize(0)));
        mockMvc.perform(put(VENDOR_PROMOTIONS + "/" + id).header("Authorization", otherOwner)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(promotion("Hijack", "FIXED", 100))))
            .andExpect(status().isNotFound());
        act(VENDOR_PROMOTIONS + "/" + id + "/pause", otherOwner, 404);
    }

    @Test
    void aGenerousRestaurantPromotionWaitsForAdminApprovalWhichCanRefuseWithAReason() throws Exception {
        var inbox = new AccountInbox(notifications, business);
        var id = create(VENDOR_PROMOTIONS, owner, promotion("Half price", "PERCENTAGE", 5_000));
        act(VENDOR_PROMOTIONS + "/" + id + "/submit", owner, 200);
        mockMvc.perform(get(ADMIN_PROMOTIONS).param("status", "PENDING_APPROVAL").header("Authorization", reader))
            .andExpect(jsonPath("$.items", hasSize(1))).andExpect(jsonPath("$.items[0].businessName").value("Chez Awa"));

        mockMvc.perform(post(ADMIN_PROMOTIONS + "/" + id + "/reject").header("Authorization", manager)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\" \"}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(post(ADMIN_PROMOTIONS + "/" + id + "/reject").header("Authorization", manager)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"Too generous\"}"))
            .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("REJECTED"));
        mockMvc.perform(get(VENDOR_PROMOTIONS).header("Authorization", owner))
            .andExpect(jsonPath("$.items[0].rejectionReason").value("Too generous"));
        assertThat(inbox.whenAtLeast(1)).singleElement().satisfies(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.OFFER_REJECTED);
            assertThat(notification.params()).containsEntry("offerName", "Half price").containsEntry("reason", "Too generous");
        });

        var lowered = promotion("Quarter off", "PERCENTAGE", 2_500);
        mockMvc.perform(put(VENDOR_PROMOTIONS + "/" + id).header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(lowered)))
            .andExpect(status().isOk());
        act(VENDOR_PROMOTIONS + "/" + id + "/submit", owner, 200);
        mockMvc.perform(get(VENDOR_PROMOTIONS).header("Authorization", owner))
            .andExpect(jsonPath("$.items[0].status").value("ACTIVE"));
    }

    @Test
    void theRestaurantIsToldWhenItsPromotionIsAccepted() throws Exception {
        var id = create(VENDOR_PROMOTIONS, owner, promotion("Half price", "PERCENTAGE", 5_000));
        act(VENDOR_PROMOTIONS + "/" + id + "/submit", owner, 200);
        act(ADMIN_PROMOTIONS + "/" + id + "/approve", manager, 200);
        act(ADMIN_PROMOTIONS + "/" + id + "/approve", manager, 409);

        var inbox = new AccountInbox(notifications, business);
        inbox.whenAtLeast(1);
        assertThat(inbox.typesAfterAPause()).containsExactly(NotificationType.OFFER_APPROVED);
        assertThat(new AccountInbox(notifications, otherBusiness).all()).isEmpty();
    }

    @Test
    void anAdminCanPauseARestaurantPromotionButNotEditIt() throws Exception {
        var id = create(VENDOR_PROMOTIONS, owner, promotion("Lunch", "PERCENTAGE", 1_000));
        act(VENDOR_PROMOTIONS + "/" + id + "/submit", owner, 200);

        mockMvc.perform(put(ADMIN_PROMOTIONS + "/" + id).header("Authorization", manager)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(promotion("Edited", "FIXED", 100))))
            .andExpect(status().isUnprocessableEntity());
        act(ADMIN_PROMOTIONS + "/" + id + "/pause", manager, 200);
    }

    @Test
    void staffCanReadButNotManageAndARestaurantCannotDiscountDeliveryOrUseAnotherRestaurantsLocation() throws Exception {
        mockMvc.perform(get(VENDOR_PROMOTIONS).header("Authorization", staff)).andExpect(status().isOk());
        mockMvc.perform(post(VENDOR_PROMOTIONS).header("Authorization", staff)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(promotion("Staff", "FIXED", 100))))
            .andExpect(status().isForbidden());

        var delivery = promotion("Free delivery", "PERCENTAGE", 10_000);
        delivery.put("target", "DELIVERY_FEE");
        mockMvc.perform(post(VENDOR_PROMOTIONS).header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(delivery)))
            .andExpect(status().isUnprocessableEntity());

        var elsewhere = promotion("Elsewhere", "FIXED", 100);
        elsewhere.put("scope", "LOCATIONS");
        elsewhere.put("locationIds", List.of(otherLocation.toString()));
        mockMvc.perform(post(VENDOR_PROMOTIONS).header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(elsewhere)))
            .andExpect(status().isUnprocessableEntity());

        var own = promotion("Own place", "FIXED", 100);
        own.put("scope", "LOCATIONS");
        own.put("locationIds", List.of(location.toString()));
        create(VENDOR_PROMOTIONS, owner, own);
    }

    @Test
    void aCodeIsUniqueCaseInsensitivelyAndKeptInCapitals() throws Exception {
        var coupon = new LinkedHashMap<String, Object>();
        coupon.put("code", "welcome10");
        coupon.put("target", "FOOD");
        coupon.put("kind", "FIXED");
        coupon.put("value", 1000);
        coupon.put("validFrom", Instant.now().minus(Duration.ofDays(1)).toString());
        coupon.put("validUntil", Instant.now().plus(Duration.ofDays(30)).toString());

        var id = create(ADMIN_COUPONS, manager, coupon);
        mockMvc.perform(post(ADMIN_COUPONS).header("Authorization", manager)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(coupon)))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("COUPON_CODE_TAKEN"));
        coupon.put("code", "no spaces");
        mockMvc.perform(post(ADMIN_COUPONS).header("Authorization", manager)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(coupon)))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get(ADMIN_COUPONS).header("Authorization", reader))
            .andExpect(jsonPath("$.items[0].code").value("WELCOME10")).andExpect(jsonPath("$.items[0].id").value(id));
    }

    @Test
    void aPausedCampaignSwitchesOffItsPromotions() throws Exception {
        var campaign = new LinkedHashMap<String, Object>();
        campaign.put("name", "Free Delivery Weekend");
        campaign.put("validFrom", Instant.now().minus(Duration.ofDays(1)).toString());
        campaign.put("validUntil", Instant.now().plus(Duration.ofDays(3)).toString());
        var campaignId = create("/api/v1/admin/campaigns", manager, campaign);
        var body = promotion("Weekend", "PERCENTAGE", 1_000);
        body.put("campaignId", campaignId);
        var id = create(ADMIN_PROMOTIONS, manager, body);
        act(ADMIN_PROMOTIONS + "/" + id + "/activate", manager, 200);
        var active = get("/api/v1/customer/promotions/active").param("locationId", location.toString()).header("Authorization", customer);
        mockMvc.perform(active).andExpect(jsonPath("$", hasSize(1)));

        act("/api/v1/admin/campaigns/" + campaignId + "/pause", manager, 200);

        mockMvc.perform(active).andExpect(jsonPath("$", hasSize(0)));
        act("/api/v1/admin/campaigns/" + campaignId + "/resume", manager, 200);
        mockMvc.perform(active).andExpect(jsonPath("$", hasSize(1)));
        mockMvc.perform(get("/api/v1/admin/campaigns").header("Authorization", reader))
            .andExpect(jsonPath("$.items[0].promotions").value(1));
    }

    @Test
    void aRestaurantCannotAttachItsPromotionToAnotherRestaurantsCampaign() throws Exception {
        var campaign = new LinkedHashMap<String, Object>();
        campaign.put("name", "Bakary only");
        campaign.put("validFrom", Instant.now().minus(Duration.ofDays(1)).toString());
        campaign.put("validUntil", Instant.now().plus(Duration.ofDays(3)).toString());
        var theirs = create("/api/v1/vendor/campaigns", otherOwner, campaign);
        var body = promotion("Mine", "FIXED", 100);
        body.put("campaignId", theirs);

        mockMvc.perform(post(VENDOR_PROMOTIONS).header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body)))
            .andExpect(status().isNotFound());
    }

    private Map<String, Object> coupon(String code, boolean listed) {
        var coupon = new LinkedHashMap<String, Object>();
        coupon.put("code", code);
        coupon.put("target", "FOOD");
        coupon.put("kind", "FIXED");
        coupon.put("value", 500);
        coupon.put("listed", listed);
        coupon.put("validFrom", Instant.now().minus(Duration.ofDays(1)).toString());
        coupon.put("validUntil", Instant.now().plus(Duration.ofDays(30)).toString());
        return coupon;
    }

    @Test
    void customersSeeTheListedCodesAndPromotionsOfEachRestaurantAndNeverTheHiddenOnes() throws Exception {
        var shown = create(ADMIN_COUPONS, manager, coupon("EVERYONE5", true));
        act(ADMIN_COUPONS + "/" + shown + "/activate", manager, 200);
        var secret = create(ADMIN_COUPONS, manager, coupon("SECRET500", false));
        act(ADMIN_COUPONS + "/" + secret + "/activate", manager, 200);
        var awaCoupon = coupon("AWAONLY5", true);
        awaCoupon.put("usageLimitPerCustomer", 1);
        var mine = create("/api/v1/vendor/coupons", owner, awaCoupon);
        act("/api/v1/vendor/coupons/" + mine + "/submit", owner, 200);
        var deal = create(VENDOR_PROMOTIONS, owner, promotion("Lunch -10%", "PERCENTAGE", 1_000));
        act(VENDOR_PROMOTIONS + "/" + deal + "/submit", owner, 200);

        var body = mockMvc.perform(get("/api/v1/customer/offers").param("locationIds", location + "," + otherLocation).header("Authorization", customer))
            .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        var codesAt = new java.util.HashMap<String, java.util.Set<String>>();
        var promotionsAt = new java.util.HashMap<String, Integer>();
        for (var entry : json.readTree(body)) {
            var codes = new java.util.TreeSet<String>();
            entry.get("coupons").forEach(code -> codes.add(code.get("code").asText()));
            codesAt.put(entry.get("locationId").asText(), codes);
            promotionsAt.put(entry.get("locationId").asText(), entry.get("promotions").size());
        }

        org.assertj.core.api.Assertions.assertThat(codesAt.get(location.toString())).containsExactly("AWAONLY5", "EVERYONE5");
        org.assertj.core.api.Assertions.assertThat(codesAt.get(otherLocation.toString())).containsExactly("EVERYONE5");
        org.assertj.core.api.Assertions.assertThat(promotionsAt.get(location.toString())).isEqualTo(1);
        org.assertj.core.api.Assertions.assertThat(promotionsAt.get(otherLocation.toString())).isZero();
    }

    private void change(String path, Object body) throws Exception {
        mockMvc.perform(put(path).header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body)))
            .andExpect(status().isOk());
    }

    private void resumeExpecting(String path, String token, String expectedStatus) throws Exception {
        mockMvc.perform(post(path + "/resume").header("Authorization", token))
            .andExpect(status().isOk()).andExpect(jsonPath("$.status").value(expectedStatus));
    }

    private Map<String, Object> couponOf(long percentage) {
        var body = coupon("LUNCH10", true);
        body.put("kind", "PERCENTAGE");
        body.put("value", percentage);
        body.put("usageLimitPerCustomer", 1);
        return body;
    }

    @Test
    void aPausedPromotionMadeMoreGenerousNeedsApprovalBeforeItIsLiveAgain() throws Exception {
        var id = create(VENDOR_PROMOTIONS, owner, promotion("Lunch", "PERCENTAGE", 1_000));
        var path = VENDOR_PROMOTIONS + "/" + id;
        act(path + "/submit", owner, 200);
        act(path + "/pause", owner, 200);
        change(path, promotion("Lunch", "PERCENTAGE", 9_000));

        resumeExpecting(path, owner, "PENDING_APPROVAL");
        mockMvc.perform(get("/api/v1/customer/promotions/active").param("locationId", location.toString()).header("Authorization", customer))
            .andExpect(jsonPath("$", hasSize(0)));

        act(ADMIN_PROMOTIONS + "/" + id + "/approve", manager, 200);
        act(path + "/pause", owner, 200);
        resumeExpecting(path, owner, "ACTIVE");
    }

    @Test
    void aPausedCouponMadeMoreGenerousNeedsApprovalBeforeItIsLiveAgain() throws Exception {
        var id = create(VENDOR_COUPONS, owner, couponOf(1_000));
        var path = VENDOR_COUPONS + "/" + id;
        act(path + "/submit", owner, 200);
        act(path + "/pause", owner, 200);
        change(path, couponOf(9_000));

        resumeExpecting(path, owner, "PENDING_APPROVAL");

        act(ADMIN_COUPONS + "/" + id + "/approve", manager, 200);
        act(path + "/pause", owner, 200);
        resumeExpecting(path, owner, "ACTIVE");
    }

    @Test
    void anApprovedPromotionChangedWhilePausedIsReviewedAgainEvenWhenAnAdminResumesIt() throws Exception {
        var id = create(VENDOR_PROMOTIONS, owner, promotion("Half price", "PERCENTAGE", 5_000));
        var path = VENDOR_PROMOTIONS + "/" + id;
        act(path + "/submit", owner, 200);
        act(ADMIN_PROMOTIONS + "/" + id + "/approve", manager, 200);
        act(path + "/pause", owner, 200);
        change(path, promotion("Half price", "PERCENTAGE", 9_000));

        resumeExpecting(ADMIN_PROMOTIONS + "/" + id, manager, "PENDING_APPROVAL");
    }

    @Test
    void aPromotionPausedByAnAdminIsOnlyResumedByAnAdmin() throws Exception {
        var id = create(VENDOR_PROMOTIONS, owner, promotion("Lunch", "PERCENTAGE", 1_000));
        var path = VENDOR_PROMOTIONS + "/" + id;
        act(path + "/submit", owner, 200);
        act(ADMIN_PROMOTIONS + "/" + id + "/pause", manager, 200);

        mockMvc.perform(post(path + "/resume").header("Authorization", owner))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("OFFER_PAUSED_BY_PLATFORM"));
        mockMvc.perform(get(VENDOR_PROMOTIONS).header("Authorization", owner))
            .andExpect(jsonPath("$.items[0].pausedByPlatform").value(true));

        resumeExpecting(ADMIN_PROMOTIONS + "/" + id, manager, "ACTIVE");
        act(path + "/pause", owner, 200);
        resumeExpecting(path, owner, "ACTIVE");
    }

    @Test
    void aCouponPausedByAnAdminIsOnlyResumedByAnAdmin() throws Exception {
        var id = create(VENDOR_COUPONS, owner, couponOf(1_000));
        var path = VENDOR_COUPONS + "/" + id;
        act(path + "/submit", owner, 200);
        act(ADMIN_COUPONS + "/" + id + "/pause", manager, 200);

        mockMvc.perform(post(path + "/resume").header("Authorization", owner))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("OFFER_PAUSED_BY_PLATFORM"));
        mockMvc.perform(get(VENDOR_COUPONS).header("Authorization", owner))
            .andExpect(jsonPath("$.items[0].pausedByPlatform").value(true));

        resumeExpecting(ADMIN_COUPONS + "/" + id, manager, "ACTIVE");
    }

    @Test
    void aCampaignPausedByAnAdminIsOnlyResumedByAnAdmin() throws Exception {
        var campaign = new LinkedHashMap<String, Object>();
        campaign.put("name", "Ramadan");
        campaign.put("validFrom", Instant.now().minus(Duration.ofDays(1)).toString());
        campaign.put("validUntil", Instant.now().plus(Duration.ofDays(3)).toString());
        var id = create("/api/v1/vendor/campaigns", owner, campaign);
        var path = "/api/v1/vendor/campaigns/" + id;
        act("/api/v1/admin/campaigns/" + id + "/pause", manager, 200);

        mockMvc.perform(post(path + "/resume").header("Authorization", owner))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("OFFER_PAUSED_BY_PLATFORM"));
        mockMvc.perform(get("/api/v1/vendor/campaigns").header("Authorization", owner))
            .andExpect(jsonPath("$.items[0].pausedByPlatform").value(true));

        resumeExpecting("/api/v1/admin/campaigns/" + id, manager, "ACTIVE");
        act(path + "/pause", owner, 200);
        resumeExpecting(path, owner, "ACTIVE");
    }

    private void remove(String path, String token, int expected) throws Exception {
        mockMvc.perform(delete(path).header("Authorization", token)).andExpect(status().is(expected));
    }

    private void expectListed(String path, String token, int count) throws Exception {
        mockMvc.perform(get(path).header("Authorization", token))
            .andExpect(jsonPath("$.items", hasSize(count)))
            .andExpect(jsonPath("$.total").value(count));
    }

    @Test
    void anEndedPromotionLeavesTheListOfTheRestaurantAndStaysWithTheAdmins() throws Exception {
        var id = create(VENDOR_PROMOTIONS, owner, promotion("Midi", "PERCENTAGE", 1000));
        remove(VENDOR_PROMOTIONS + "/" + id, owner, 409);

        act(VENDOR_PROMOTIONS + "/" + id + "/end", owner, 200);
        remove(VENDOR_PROMOTIONS + "/" + id, staff, 403);
        remove(VENDOR_PROMOTIONS + "/" + id, otherOwner, 404);
        expectListed(VENDOR_PROMOTIONS, owner, 1);
        remove(VENDOR_PROMOTIONS + "/" + id, owner, 204);

        expectListed(VENDOR_PROMOTIONS, owner, 0);
        expectListed(ADMIN_PROMOTIONS, manager, 1);
        remove(VENDOR_PROMOTIONS + "/" + id, owner, 204);
    }

    @Test
    void aPromotionWhoseDatesHavePassedCanBeRemovedAndNeverComesBack() throws Exception {
        var over = promotion("Hier", "PERCENTAGE", 1000);
        over.put("validFrom", Instant.now().minus(Duration.ofDays(3)).toString());
        over.put("validUntil", Instant.now().minus(Duration.ofDays(1)).toString());
        var id = create(VENDOR_PROMOTIONS, owner, over);
        act(VENDOR_PROMOTIONS + "/" + id + "/submit", owner, 200);

        remove(VENDOR_PROMOTIONS + "/" + id, owner, 204);

        expectListed(VENDOR_PROMOTIONS, owner, 0);
        act(VENDOR_PROMOTIONS + "/" + id + "/pause", owner, 409);
        mockMvc.perform(get(ADMIN_PROMOTIONS).header("Authorization", manager))
            .andExpect(jsonPath("$.items[0].status").value("ENDED"));
    }

    @Test
    void endedCouponsAndCampaignsAreRemovedTheSameWay() throws Exception {
        var coupon = promotion("Bamako", "PERCENTAGE", 1000);
        coupon.put("code", "BAMAKO10");
        var couponId = create(VENDOR_COUPONS, owner, coupon);
        var campaigns = "/api/v1/vendor/campaigns";
        var campaignId = create(campaigns, owner, Map.of(
            "name", "Ramadan", "validFrom", Instant.now().toString(),
            "validUntil", Instant.now().plus(Duration.ofDays(3)).toString()));

        for (var path : List.of(VENDOR_COUPONS + "/" + couponId, campaigns + "/" + campaignId)) {
            remove(path, owner, 409);
            act(path + "/end", owner, 200);
            remove(path, owner, 204);
        }

        expectListed(VENDOR_COUPONS, owner, 0);
        expectListed(campaigns, owner, 0);
        expectListed(ADMIN_COUPONS, manager, 1);
    }
}
