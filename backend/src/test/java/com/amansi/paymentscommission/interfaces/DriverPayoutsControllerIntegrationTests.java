package com.amansi.paymentscommission.interfaces;

import com.amansi.deliverydispatch.application.DeliveryCompleted;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.paymentscommission.application.DriverEarningsService;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.AdminTokens;
import com.amansi.testsupport.FixedNoonClockConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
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
@Import(FixedNoonClockConfiguration.class)
class DriverPayoutsControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String DRIVER = "/api/v1/driver";
    private static final String ADMIN = "/api/v1/admin/driver-withdrawals";

    @Autowired MockMvc mockMvc;
    @Autowired ObjectMapper objectMapper;
    @Autowired TokenService tokenService;
    @Autowired DriverEarningsService earnings;
    @Autowired RoleRepository roleRepository;
    @Autowired AdminUserRepository adminUserRepository;
    @Autowired PasswordEncoder passwordEncoder;
    @Autowired Clock clock;
    @Autowired DriverAccountRepository driverAccounts;
    @Autowired StringRedisTemplate redis;

    AdminTokens adminTokens;
    UUID driverId;
    String driver;

    @BeforeEach
    void setUp() {
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        adminTokens = new AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock);
        driverId = new DispatchScenario(driverAccounts, seed).approvedDriver();
        driver = bearer(driverId, ActorType.DRIVER);
    }

    private String bearer(UUID id, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(id, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private void earn(UUID who, long amount, String at) {
        earnings.record(new DeliveryCompleted(
            UUID.randomUUID(), who, "AMS-" + UUID.randomUUID().toString().substring(0, 6),
            Money.of(amount, CurrencyCode.XOF), Instant.parse(at)));
    }

    private JsonNode body(MockHttpServletRequestBuilder request) throws Exception {
        return objectMapper.readTree(mockMvc.perform(request).andExpect(status().is2xxSuccessful()).andReturn().getResponse().getContentAsString());
    }

    private MockHttpServletRequestBuilder json(MockHttpServletRequestBuilder request, String token, String content) {
        return request.header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(content);
    }

    private String requestVerificationCode() throws Exception {
        mockMvc.perform(post(DRIVER + "/payout-account/code").header("Authorization", driver))
            .andExpect(status().isAccepted());
        var phone = driverAccounts.findById(driverId).orElseThrow().phoneNumber().value();
        return redis.<String, String>opsForHash().get("otp:DRIVER_PAYOUT_ACCOUNT_CHANGE:" + phone, "code");
    }

    private void addAccount() throws Exception {
        var code = requestVerificationCode();
        mockMvc.perform(json(put(DRIVER + "/payout-account"), driver,
                "{\"accountReference\":\"moussa@email.com\",\"verificationCode\":\"" + code + "\"}"))
            .andExpect(status().isOk());
    }

    private long available() throws Exception {
        return body(get(DRIVER + "/earnings/summary").param("period", "TODAY").header("Authorization", driver))
            .get("available").get("amountMinorUnits").asLong();
    }

    @Test
    void everyRouteNeedsADriverToken() throws Exception {
        var routes = new MockHttpServletRequestBuilder[] {
            get(DRIVER + "/earnings/summary").param("period", "TODAY"), get(DRIVER + "/earnings/transactions"),
            post(DRIVER + "/withdrawals"), get(DRIVER + "/withdrawals"), get(DRIVER + "/payout-account"),
            put(DRIVER + "/payout-account")};
        for (var route : routes) {
            mockMvc.perform(route).andExpect(status().isUnauthorized());
            mockMvc.perform(route.header("Authorization", bearer(UUID.randomUUID(), ActorType.CUSTOMER)))
                .andExpect(status().isUnauthorized());
        }
    }

    @Test
    void theSummaryCountsEachPeriodFromItsStartInUtc() throws Exception {
        earn(driverId, 1850, "2026-09-26T11:00:00Z");
        earn(driverId, 1850, "2026-09-22T09:00:00Z");
        earn(driverId, 2000, "2026-09-02T09:00:00Z");
        earn(driverId, 3000, "2026-08-30T09:00:00Z");

        var today = body(get(DRIVER + "/earnings/summary").param("period", "TODAY").header("Authorization", driver));
        var week = body(get(DRIVER + "/earnings/summary").param("period", "WEEK").header("Authorization", driver));
        var month = body(get(DRIVER + "/earnings/summary").param("period", "MONTH").header("Authorization", driver));

        assertThat(today.get("deliveries").asInt()).isEqualTo(1);
        assertThat(today.get("earning").get("amountMinorUnits").asLong()).isEqualTo(1850);
        assertThat(week.get("deliveries").asInt()).isEqualTo(2);
        assertThat(week.get("earning").get("amountMinorUnits").asLong()).isEqualTo(3700);
        assertThat(month.get("deliveries").asInt()).isEqualTo(3);
        assertThat(month.get("earning").get("amountMinorUnits").asLong()).isEqualTo(5700);
        assertThat(month.get("available").get("amountMinorUnits").asLong()).isEqualTo(8700);
        assertThat(month.get("minimumWithdrawal").get("amountMinorUnits").asLong()).isEqualTo(1000);
        assertThat(month.get("earning").get("currency").asString()).isEqualTo("XOF");
    }

    @Test
    void anotherDriversEarningsAreNeverIncluded() throws Exception {
        earn(UUID.randomUUID(), 5000, "2026-09-26T11:00:00Z");

        assertThat(available()).isZero();
    }

    @Test
    void recordingTheSameDeliveryTwiceCountsItOnce() throws Exception {
        var completed = new DeliveryCompleted(
            UUID.randomUUID(), driverId, "AMS-ONCE01", Money.of(1850, CurrencyCode.XOF), Instant.parse("2026-09-26T11:00:00Z"));

        earnings.record(completed);
        earnings.record(completed);

        assertThat(available()).isEqualTo(1850);
    }

    @Test
    void thePayoutAccountIsEmptyUntilTheDriverAddsOne() throws Exception {
        mockMvc.perform(get(DRIVER + "/payout-account").header("Authorization", driver)).andExpect(status().isNoContent());

        addAccount();

        mockMvc.perform(get(DRIVER + "/payout-account").header("Authorization", driver))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.provider").value("STRIPE_TEST"))
            .andExpect(jsonPath("$.accountReference").value("moussa@email.com"));
        mockMvc.perform(json(put(DRIVER + "/payout-account"), driver, "{\"accountReference\":\"  \",\"verificationCode\":\"1234\"}"))
            .andExpect(status().isBadRequest());
    }

    @Test
    void thePayoutAccountCannotBeChangedWithoutTheCodeSentToTheRidersPhone() throws Exception {
        mockMvc.perform(json(put(DRIVER + "/payout-account"), driver, "{\"accountReference\":\"thief@email.com\"}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(json(put(DRIVER + "/payout-account"), driver,
                "{\"accountReference\":\"thief@email.com\",\"verificationCode\":\"1234\"}"))
            .andExpect(status().isGone());

        var code = requestVerificationCode();
        var wrong = "0000".equals(code) ? "1111" : "0000";
        mockMvc.perform(json(put(DRIVER + "/payout-account"), driver,
                "{\"accountReference\":\"thief@email.com\",\"verificationCode\":\"" + wrong + "\"}"))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(get(DRIVER + "/payout-account").header("Authorization", driver)).andExpect(status().isNoContent());
    }

    @Test
    void aCodeChangesThePayoutAccountOnlyOnce() throws Exception {
        var code = requestVerificationCode();
        var request = "{\"accountReference\":\"moussa@email.com\",\"verificationCode\":\"" + code + "\"}";

        mockMvc.perform(json(put(DRIVER + "/payout-account"), driver, request)).andExpect(status().isOk());
        mockMvc.perform(json(put(DRIVER + "/payout-account"), driver, request)).andExpect(status().isGone());
    }

    @Test
    void aWithdrawalNeedsAPayoutAccountTheMinimumAndEnoughBalance() throws Exception {
        earn(driverId, 5000, "2026-09-26T11:00:00Z");

        mockMvc.perform(json(post(DRIVER + "/withdrawals"), driver, "{\"amountMinorUnits\":2000}"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("PAYOUT_ACCOUNT_REQUIRED"));
        addAccount();
        mockMvc.perform(json(post(DRIVER + "/withdrawals"), driver, "{\"amountMinorUnits\":500}"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("WITHDRAWAL_BELOW_MINIMUM"));
        mockMvc.perform(json(post(DRIVER + "/withdrawals"), driver, "{\"amountMinorUnits\":5001}"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("INSUFFICIENT_BALANCE"));
        mockMvc.perform(json(post(DRIVER + "/withdrawals"), driver, "{\"amountMinorUnits\":0}"))
            .andExpect(status().isBadRequest());
        assertThat(available()).isEqualTo(5000);
    }

    @Test
    void aWithdrawalMovesTheAmountFromAvailableToPending() throws Exception {
        earn(driverId, 5000, "2026-09-26T11:00:00Z");
        addAccount();

        mockMvc.perform(json(post(DRIVER + "/withdrawals"), driver, "{\"amountMinorUnits\":2000}"))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.status").value("REQUESTED"))
            .andExpect(jsonPath("$.amount.amountMinorUnits").value(2000))
            .andExpect(jsonPath("$.accountReference").value("moussa@email.com"));

        var summary = body(get(DRIVER + "/earnings/summary").param("period", "TODAY").header("Authorization", driver));
        assertThat(summary.get("available").get("amountMinorUnits").asLong()).isEqualTo(3000);
        assertThat(summary.get("pending").get("amountMinorUnits").asLong()).isEqualTo(2000);
        assertThat(summary.get("paidOut").get("amountMinorUnits").asLong()).isZero();
    }

    @Test
    void twoWithdrawalsAtTheSameTimeCanNeverSpendMoreThanTheBalance() throws Exception {
        earn(driverId, 5000, "2026-09-26T11:00:00Z");
        addAccount();
        var ready = new CountDownLatch(2);
        var go = new CountDownLatch(1);
        var executor = Executors.newFixedThreadPool(2);
        Callable<Integer> attempt = () -> {
            ready.countDown();
            go.await();
            return mockMvc.perform(json(post(DRIVER + "/withdrawals"), driver, "{\"amountMinorUnits\":3000}"))
                .andReturn().getResponse().getStatus();
        };
        var first = executor.submit(attempt);
        var second = executor.submit(attempt);
        ready.await();
        go.countDown();

        var statuses = List.of(first.get(), second.get());
        executor.shutdownNow();

        assertThat(statuses).containsExactlyInAnyOrder(201, 409);
        assertThat(available()).isEqualTo(2000);
    }

    @Test
    void theSameWithdrawalSentAgainReturnsTheFirstOneEvenWhenItUsedTheWholeBalance() throws Exception {
        earn(driverId, 5000, "2026-09-26T11:00:00Z");
        addAccount();
        var requestId = UUID.randomUUID();

        var first = body(withdrawal(driver, 5000, requestId));
        var again = body(withdrawal(driver, 5000, requestId));

        assertThat(again).isEqualTo(first);
        assertThat(available()).isZero();
        assertThat(withdrawalCount()).isEqualTo(1);
    }

    @Test
    void theSameWithdrawalSentTwiceAtTheSameMomentCreatesOne() throws Exception {
        earn(driverId, 9000, "2026-09-26T11:00:00Z");
        addAccount();
        var requestId = UUID.randomUUID();
        var ready = new CountDownLatch(2);
        var go = new CountDownLatch(1);
        Callable<Integer> attempt = () -> {
            ready.countDown();
            go.await();
            return mockMvc.perform(withdrawal(driver, 3000, requestId)).andReturn().getResponse().getStatus();
        };

        try (var executor = Executors.newFixedThreadPool(2)) {
            var first = executor.submit(attempt);
            var second = executor.submit(attempt);
            ready.await();
            go.countDown();
            assertThat(List.of(first.get(), second.get())).containsExactly(201, 201);
        }

        assertThat(withdrawalCount()).isEqualTo(1);
        assertThat(available()).isEqualTo(6000);
    }

    @Test
    void aRequestIdReusedWithAnotherAmountIsRefused() throws Exception {
        earn(driverId, 9000, "2026-09-26T11:00:00Z");
        addAccount();
        var requestId = UUID.randomUUID();
        body(withdrawal(driver, 3000, requestId));

        mockMvc.perform(withdrawal(driver, 4000, requestId))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REQUEST_ALREADY_USED"));

        assertThat(available()).isEqualTo(6000);
    }

    @Test
    void aNewRequestIdIsNeverAWayAroundTheAvailableBalance() throws Exception {
        earn(driverId, 9000, "2026-09-26T11:00:00Z");
        addAccount();
        body(withdrawal(driver, 5000, UUID.randomUUID()));

        mockMvc.perform(withdrawal(driver, 4001, UUID.randomUUID()))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("INSUFFICIENT_BALANCE"));
        body(withdrawal(driver, 4000, UUID.randomUUID()));

        assertThat(available()).isZero();
    }

    @Test
    void aRefusedWithdrawalCanBeCorrectedWithTheSameRequestId() throws Exception {
        earn(driverId, 5000, "2026-09-26T11:00:00Z");
        addAccount();
        var requestId = UUID.randomUUID();
        mockMvc.perform(withdrawal(driver, 6000, requestId)).andExpect(status().isConflict());

        body(withdrawal(driver, 5000, requestId));

        assertThat(withdrawalCount()).isEqualTo(1);
    }

    @Test
    void anotherRiderNeverReadsAWithdrawalThroughItsRequestId() throws Exception {
        earn(driverId, 5000, "2026-09-26T11:00:00Z");
        addAccount();
        var requestId = UUID.randomUUID();
        body(withdrawal(driver, 2000, requestId));

        mockMvc.perform(withdrawal(bearer(UUID.randomUUID(), ActorType.DRIVER), 2000, requestId))
            .andExpect(status().is4xxClientError()).andExpect(jsonPath("$.accountReference").doesNotExist());
    }

    @Test
    void withoutARequestIdEachWithdrawalStaysSeparateForOlderApps() throws Exception {
        earn(driverId, 5000, "2026-09-26T11:00:00Z");
        addAccount();

        body(json(post(DRIVER + "/withdrawals"), driver, "{\"amountMinorUnits\":2000}"));
        body(json(post(DRIVER + "/withdrawals"), driver, "{\"amountMinorUnits\":2000}"));

        assertThat(withdrawalCount()).isEqualTo(2);
    }

    private MockHttpServletRequestBuilder withdrawal(String token, long amount, UUID requestId) {
        return json(post(DRIVER + "/withdrawals"), token,
            "{\"amountMinorUnits\":" + amount + ",\"requestId\":\"" + requestId + "\"}");
    }

    private long withdrawalCount() throws Exception {
        return body(get(DRIVER + "/withdrawals").header("Authorization", driver)).get("total").asLong();
    }

    @Test
    void theHistoryAndTheTransactionsListEarningsAndWithdrawalsNewestFirst() throws Exception {
        earn(driverId, 5000, "2026-09-26T08:00:00Z");
        addAccount();
        mockMvc.perform(json(post(DRIVER + "/withdrawals"), driver, "{\"amountMinorUnits\":2000}")).andExpect(status().isCreated());
        earn(driverId, 1850, "2026-09-26T09:00:00Z");

        mockMvc.perform(get(DRIVER + "/withdrawals").header("Authorization", driver))
            .andExpect(status().isOk()).andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].status").value("REQUESTED"));
        mockMvc.perform(get(DRIVER + "/earnings/transactions").header("Authorization", driver))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(3))
            .andExpect(jsonPath("$.items", hasSize(3)))
            .andExpect(jsonPath("$.items[0].kind").value("WITHDRAWAL"))
            .andExpect(jsonPath("$.items[1].kind").value("EARNING"))
            .andExpect(jsonPath("$.items[1].amount.amountMinorUnits").value(1850))
            .andExpect(jsonPath("$.items[2].amount.amountMinorUnits").value(5000));
    }

    @Test
    void anAdminPaysAWithdrawalAndThePendingBecomesPaidOut() throws Exception {
        earn(driverId, 5000, "2026-09-26T11:00:00Z");
        addAccount();
        var id = body(json(post(DRIVER + "/withdrawals"), driver, "{\"amountMinorUnits\":2000}")).get("id").asString();
        var admin = adminTokens.bearerWith(Set.of(Permission.PAYOUT_READ, Permission.PAYOUT_MANAGE));

        mockMvc.perform(get(ADMIN).param("status", "REQUESTED").header("Authorization", admin))
            .andExpect(status().isOk()).andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].driverId").value(driverId.toString()));
        mockMvc.perform(post(ADMIN + "/" + id + "/pay").header("Authorization", admin))
            .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("PAID"));

        var summary = body(get(DRIVER + "/earnings/summary").param("period", "TODAY").header("Authorization", driver));
        assertThat(summary.get("paidOut").get("amountMinorUnits").asLong()).isEqualTo(2000);
        assertThat(summary.get("pending").get("amountMinorUnits").asLong()).isZero();
        assertThat(summary.get("available").get("amountMinorUnits").asLong()).isEqualTo(3000);
        mockMvc.perform(post(ADMIN + "/" + id + "/pay").header("Authorization", admin))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("WITHDRAWAL_ALREADY_HANDLED"));
    }

    @Test
    void aRejectedWithdrawalGivesTheMoneyBackAndKeepsTheReason() throws Exception {
        earn(driverId, 5000, "2026-09-26T11:00:00Z");
        addAccount();
        var id = body(json(post(DRIVER + "/withdrawals"), driver, "{\"amountMinorUnits\":2000}")).get("id").asString();
        var admin = adminTokens.bearerWith(Set.of(Permission.PAYOUT_READ, Permission.PAYOUT_MANAGE));

        mockMvc.perform(json(post(ADMIN + "/" + id + "/reject"), admin, "{\"reason\":\"  \"}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(json(post(ADMIN + "/" + id + "/reject"), admin, "{\"reason\":\"Compte invalide\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("REJECTED"))
            .andExpect(jsonPath("$.rejectReason").value("Compte invalide"));

        assertThat(available()).isEqualTo(5000);
        mockMvc.perform(get(DRIVER + "/withdrawals").header("Authorization", driver))
            .andExpect(jsonPath("$.items[0].rejectReason").value("Compte invalide"));
    }

    @Test
    void payoutAdministrationNeedsItsPermissionsAndAnAdminToken() throws Exception {
        var reader = adminTokens.bearerWith(Set.of(Permission.PAYOUT_READ));
        var nobody = adminTokens.bearerWith(Set.of(Permission.ORDER_READ));

        mockMvc.perform(get(ADMIN)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(ADMIN).header("Authorization", driver)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(ADMIN).header("Authorization", nobody)).andExpect(status().isForbidden());
        mockMvc.perform(get(ADMIN).header("Authorization", reader)).andExpect(status().isOk());
        mockMvc.perform(post(ADMIN + "/" + UUID.randomUUID() + "/pay").header("Authorization", reader))
            .andExpect(status().isForbidden());
        var manager = adminTokens.bearerWith(Set.of(Permission.PAYOUT_MANAGE));
        mockMvc.perform(post(ADMIN + "/" + UUID.randomUUID() + "/pay").header("Authorization", manager))
            .andExpect(status().isNotFound());
    }
}
