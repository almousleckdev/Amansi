package com.amansi.promotions.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.promotions.application.CouponGiftService;
import com.amansi.testsupport.AdminTokens;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.ReferralSeed;
import com.amansi.testsupport.SeedDataSource;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import tools.jackson.databind.ObjectMapper;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CouponGiftIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String SETTINGS = "/api/v1/admin/coupon-gifts";
    private static final String COUPONS = "/api/v1/customer/coupons";
    private static final String CAMPAIGNS = "/api/v1/admin/campaigns";

    @Autowired
    MockMvc mockMvc;

    @Autowired
    ObjectMapper json;

    @Autowired
    TokenService tokenService;

    @Autowired
    RoleRepository roles;

    @Autowired
    AdminUserRepository admins;

    @Autowired
    PasswordEncoder passwords;

    @Autowired
    Clock clock;

    @Autowired
    CouponGiftService gifts;

    JdbcTemplate jdbc;
    StorefrontSeed seed;
    ReferralSeed orders;
    UUID business;
    UUID location;
    UUID customer;
    String manager;
    String reader;

    @BeforeEach
    void seedData() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        jdbc = new JdbcTemplate(SeedDataSource.of(postgres.getJdbcUrl()));
        orders = new ReferralSeed(postgres.getJdbcUrl());
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        customer = seed.customerWithPhone();
        var tokens = new AdminTokens(roles, admins, passwords, tokenService, clock);
        manager = tokens.bearerWith(Set.of(Permission.PROMOTION_READ, Permission.PROMOTION_MANAGE));
        reader = tokens.bearerWith(Set.of(Permission.PROMOTION_READ));
    }

    private ResultActions send(MockHttpServletRequestBuilder request, String token, Object body) throws Exception {
        return mockMvc.perform(request.header("Authorization", token)
            .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body)));
    }

    private ResultActions as(UUID customerId, MockHttpServletRequestBuilder request) throws Exception {
        return mockMvc.perform(request.header("Authorization",
            "Bearer " + tokenService.issueAccessToken(customerId, ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15))));
    }

    private ResultActions ask(UUID customerId) throws Exception {
        return as(customerId, post(COUPONS + "/gift"));
    }

    private void switchOn(String rule, long amount) throws Exception {
        send(put(SETTINGS + "/rules/" + rule), manager,
            Map.of("enabled", true, "coupon", Map.of("amount", amount, "minimumOrder", 5_000), "validDays", 7)).andExpect(status().isOk());
    }

    private void budget(long amount) throws Exception {
        send(put(SETTINGS + "/budget"), manager, Map.of("monthlyBudget", amount)).andExpect(status().isOk());
    }

    private UUID campaign(long couponAmount, Long budget) throws Exception {
        var body = new LinkedHashMap<String, Object>();
        body.put("name", "Nouvel An");
        body.put("headline", "Bonne année");
        body.put("feastId", seed.feast("NEW_YEAR"));
        body.put("budget", budget);
        body.put("coupon", Map.of("amount", couponAmount, "minimumOrder", 5_000));
        body.put("validFrom", Instant.now().minus(Duration.ofDays(1)).toString());
        body.put("validUntil", Instant.now().plus(Duration.ofDays(3)).toString());
        var created = send(post(CAMPAIGNS), manager, body).andExpect(status().isCreated())
            .andExpect(jsonPath("$.coupon.amount").value(couponAmount)).andReturn().getResponse().getContentAsString();
        return UUID.fromString(json.readTree(created).get("id").asText());
    }

    private UUID delivered(UUID customerId, int daysAgo) {
        var order = seed.order(
            customerId, business, location, "AMS-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase(), "READY_FOR_PICKUP");
        orders.markDelivered(order, 6_000);
        jdbc.update("update cartordering.orders set delivered_at = now() - make_interval(days => ?) where id = ?", daysAgo, order);
        return order;
    }

    private void givenDaysAgo(UUID customerId, int days) {
        jdbc.update("""
            update promotions.coupon_gift
            set given_on = given_on - ?, given_at = given_at - make_interval(days => ?) where customer_id = ?
            """, days, days, customerId);
    }

    private void expire(UUID customerId) {
        jdbc.update("update promotions.coupon_gift set valid_until = now() - interval '1 minute' where customer_id = ?", customerId);
    }

    private void redeem(UUID customerId, String status) {
        jdbc.update("""
            insert into promotions.coupon_redemption (id, coupon_id, customer_id, order_id, status, amount_minor_units, reserved_at)
            select gen_random_uuid(), coupon_id, customer_id, gen_random_uuid(), ?, amount_minor_units, now()
            from promotions.coupon_gift where customer_id = ?
            """, status, customerId);
    }

    private long committed() throws Exception {
        var body = mockMvc.perform(get(SETTINGS).header("Authorization", reader)).andReturn().getResponse().getContentAsString();
        return json.readTree(body).get("committed").asLong();
    }

    @Test
    void theBudgetStartsAtOneHundredThousandAndNothingIsGivenUntilAnAdminSwitchesItOn() throws Exception {
        mockMvc.perform(get(SETTINGS).header("Authorization", reader))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.monthlyBudget").value(100_000))
            .andExpect(jsonPath("$.left").value(100_000))
            .andExpect(jsonPath("$.rules", hasSize(2)))
            .andExpect(jsonPath("$.rules[0].reason").value("WELCOME"))
            .andExpect(jsonPath("$.rules[0].enabled").value(false));

        ask(customer).andExpect(status().isNoContent());
    }

    @Test
    void anAdminWithTheRightPermissionChangesTheBudgetAndTheRulesAndEachChangeIsRecorded() throws Exception {
        mockMvc.perform(get(SETTINGS)).andExpect(status().isUnauthorized());
        send(put(SETTINGS + "/budget"), reader, Map.of("monthlyBudget", 5)).andExpect(status().isForbidden());
        send(put(SETTINGS + "/rules/WELCOME"), reader, Map.of("enabled", false)).andExpect(status().isForbidden());
        send(put(SETTINGS + "/budget"), manager, Map.of("monthlyBudget", -1)).andExpect(status().isBadRequest());

        send(put(SETTINGS + "/budget"), manager, Map.of("monthlyBudget", 250_000))
            .andExpect(status().isOk()).andExpect(jsonPath("$.monthlyBudget").value(250_000));
        switchOn("WELCOME", 1_234);

        assertThat(audits("COUPON_BUDGET_CHANGED", "monthly budget: 100000 to 250000")).isEqualTo(1);
        assertThat(audits("COUPON_GIFT_RULE_CHANGED", "on, amount 1234, minimum order 5000, days 7")).isEqualTo(1);
    }

    private int audits(String action, String detail) {
        return jdbc.queryForObject(
            "select count(*) from platformadmin.audit_log where action = ? and metadata::text like ? and occurred_at > now() - interval '1 minute'",
            Integer.class, action, "%" + detail + "%");
    }

    @Test
    void aRuleThatIsIncompleteOrTooGenerousIsRefused() throws Exception {
        send(put(SETTINGS + "/rules/WELCOME"), manager, Map.of("enabled", true)).andExpect(status().isBadRequest());
        send(put(SETTINGS + "/rules/WELCOME"), manager,
            Map.of("enabled", true, "coupon", Map.of("amount", 2_000, "minimumOrder", 1_000), "validDays", 7)).andExpect(status().isBadRequest());
        send(put(SETTINGS + "/rules/CAMPAIGN"), manager, Map.of("enabled", false)).andExpect(status().isBadRequest());
    }

    @Test
    void aNewCustomerReceivesOneWelcomeCouponAndFindsItInTheirList() throws Exception {
        switchOn("WELCOME", 1_000);

        ask(customer).andExpect(status().isOk())
            .andExpect(jsonPath("$.value").value(1_000)).andExpect(jsonPath("$.kind").value("FIXED"))
            .andExpect(jsonPath("$.minimumOrder").value(5_000)).andExpect(jsonPath("$.state").value("AVAILABLE"))
            .andExpect(jsonPath("$.giftReason").value("WELCOME"));
        assertThat(committed()).isEqualTo(1_000);
        ask(customer).andExpect(status().isNoContent());
        givenDaysAgo(customer, 3);
        ask(customer).andExpect(status().isNoContent());

        as(customer, get(COUPONS)).andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(1)));
        as(seed.customerWithPhone(), get(COUPONS)).andExpect(jsonPath("$", hasSize(0)));
    }

    @Test
    void aCouponNeedsAConfirmedPhoneAndNoOrderInProgress() throws Exception {
        switchOn("WELCOME", 1_000);
        var withoutPhone = UUID.randomUUID();
        jdbc.update("insert into customeridentity.customer_account (id, google_subject) values (?, ?)", withoutPhone, "g-" + withoutPhone);

        ask(withoutPhone).andExpect(status().isNoContent());

        orders.markPaidInProgress(seed.order(customer, business, location, "AMS-RUNNING1", "PLACED"));
        ask(customer).andExpect(status().isNoContent());
    }

    @Test
    void aCustomerWhoStayedAwayThirtyDaysReceivesOneCouponPerAbsence() throws Exception {
        switchOn("WELCOME", 1_000);
        switchOn("RETURN", 1_500);
        var order = delivered(customer, 29);
        ask(customer).andExpect(status().isNoContent());

        jdbc.update("update cartordering.orders set delivered_at = now() - interval '31 days' where id = ?", order);
        ask(customer).andExpect(status().isOk()).andExpect(jsonPath("$.giftReason").value("RETURN")).andExpect(jsonPath("$.value").value(1_500));
        givenDaysAgo(customer, 5);
        ask(customer).andExpect(status().isNoContent());

        givenDaysAgo(customer, 60);
        ask(customer).andExpect(status().isOk());
    }

    @Test
    void aCampaignGivesItsCouponOnceUntilItEndsAndStopsAtItsBudget() throws Exception {
        var campaign = campaign(2_000, 4_000L);
        var second = seed.customerWithPhone();
        var third = seed.customerWithPhone();

        ask(customer).andExpect(status().isOk())
            .andExpect(jsonPath("$.giftReason").value("CAMPAIGN")).andExpect(jsonPath("$.campaignTitle").value("Bonne année"));
        givenDaysAgo(customer, 1);
        ask(customer).andExpect(status().isNoContent());
        ask(second).andExpect(status().isOk());
        ask(third).andExpect(status().isNoContent());

        mockMvc.perform(get(CAMPAIGNS).header("Authorization", reader))
            .andExpect(jsonPath("$.items[0].couponsGiven").value(2)).andExpect(jsonPath("$.items[0].coupons").value(0));
        expire(second);
        ask(third).andExpect(status().isOk());

        var until = jdbc.queryForObject("select valid_until from promotions.campaign where id = ?", java.sql.Timestamp.class, campaign);
        assertThat(jdbc.queryForObject("select valid_until from promotions.coupon_gift where customer_id = ?", java.sql.Timestamp.class, third))
            .isEqualTo(until);
    }

    @Test
    void aPausedCampaignGivesNothingMoreButItsCouponsStay() throws Exception {
        var campaign = campaign(2_000, null);
        ask(customer).andExpect(status().isOk());

        mockMvc.perform(post(CAMPAIGNS + "/" + campaign + "/pause").header("Authorization", manager)).andExpect(status().isOk());

        ask(seed.customerWithPhone()).andExpect(status().isNoContent());
        as(customer, get(COUPONS)).andExpect(jsonPath("$[0].state").value("AVAILABLE"));
    }

    @Test
    void anExpiredUnusedCouponReturnsToTheBudgetAndAUsedOneDoesNot() throws Exception {
        switchOn("WELCOME", 1_000);
        budget(1_000);
        ask(customer).andExpect(status().isOk());
        var next = seed.customerWithPhone();
        ask(next).andExpect(status().isNoContent());

        redeem(customer, "CONSUMED");
        expire(customer);
        ask(next).andExpect(status().isNoContent());

        jdbc.update("update promotions.coupon_redemption set status = 'RELEASED' where customer_id = ?", customer);
        ask(next).andExpect(status().isOk());
        assertThat(committed()).isEqualTo(1_000);
    }

    @Test
    void aSmallerBudgetKeepsEveryCouponAlreadyGivenAndANewMonthStartsAgain() throws Exception {
        switchOn("WELCOME", 1_000);
        ask(customer).andExpect(status().isOk());

        budget(0);
        as(customer, get(COUPONS)).andExpect(jsonPath("$[0].state").value("AVAILABLE"));
        ask(seed.customerWithPhone()).andExpect(status().isNoContent());

        budget(1_000);
        ask(seed.customerWithPhone()).andExpect(status().isNoContent());
        givenDaysAgo(customer, 40);
        ask(seed.customerWithPhone()).andExpect(status().isOk());
    }

    @Test
    void theLastOfTheBudgetGoesToOneOfManyCustomersAskingTogether() throws Exception {
        switchOn("WELCOME", 1_000);
        budget(1_000);
        var customers = List.of(
            seed.customerWithPhone(), seed.customerWithPhone(), seed.customerWithPhone(), seed.customerWithPhone(), seed.customerWithPhone());

        assertThat(givenTogether(customers)).isEqualTo(1);
        assertThat(committed()).isEqualTo(1_000);
    }

    @Test
    void oneCustomerAskingManyTimesTogetherReceivesOneCoupon() throws Exception {
        switchOn("WELCOME", 1_000);

        assertThat(givenTogether(List.of(customer, customer, customer, customer, customer))).isEqualTo(1);
        assertThat(orders.couponsHeldBy(customer)).isEqualTo(1);
    }

    private long givenTogether(List<UUID> customers) throws Exception {
        try (var threads = Executors.newFixedThreadPool(customers.size())) {
            var calls = customers.stream().map(id -> (Callable<Boolean>) () -> gifts.giveTodaysCoupon(id).isPresent()).toList();
            var given = 0;
            for (var answer : threads.invokeAll(calls)) {
                given += answer.get() ? 1 : 0;
            }
            return given;
        }
    }

    @Test
    void aRestaurantCampaignNeverGivesACoupon() throws Exception {
        var owner = "Bearer " + tokenService.issueAccessToken(
            seed.staffAccount(business, "OWNER"), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15));
        send(post("/api/v1/vendor/campaigns"), owner, Map.of(
            "name", "Anniversaire", "validFrom", Instant.now().minus(Duration.ofDays(1)).toString(),
            "validUntil", Instant.now().plus(Duration.ofDays(3)).toString(),
            "coupon", Map.of("amount", 1_000, "minimumOrder", 5_000))).andExpect(status().isCreated());

        assertThat(jdbc.queryForObject(
            "select count(*) from promotions.campaign where coupon_amount_minor_units is not null", Integer.class)).isZero();
    }
}
