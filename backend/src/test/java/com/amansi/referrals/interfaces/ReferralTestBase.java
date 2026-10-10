package com.amansi.referrals.interfaces;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.referrals.application.ReferralMaintenanceService;
import com.amansi.referrals.application.ReferralQualificationService;
import com.amansi.referrals.application.ReferralUnlockService;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.AdminTokens;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.ReferralSeed;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.function.BooleanSupplier;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
abstract class ReferralTestBase extends PostgresRedisIntegrationTest {

    protected static final String CUSTOMER = "/api/v1/customer/referrals";
    protected static final String ADMIN = "/api/v1/admin";
    private static final AtomicInteger PHONES = new AtomicInteger(100_000);

    @Autowired protected MockMvc mockMvc;
    @Autowired protected ObjectMapper objectMapper;
    @Autowired protected TokenService tokenService;
    @Autowired protected CustomerAccountRepository accounts;
    @Autowired protected ReferralQualificationService qualification;
    @Autowired protected ReferralUnlockService unlock;
    @Autowired protected ReferralMaintenanceService maintenance;
    @Autowired protected RoleRepository roleRepository;
    @Autowired protected AdminUserRepository adminUserRepository;
    @Autowired protected PasswordEncoder passwordEncoder;
    @Autowired protected Clock clock;

    protected StorefrontSeed seed;
    protected ReferralSeed referralSeed;
    protected UUID businessId;
    protected UUID locationId;
    protected String adminManager;
    protected String adminReader;

    @BeforeEach
    void prepareReferralWorld() {
        SharedContainers.flushRedis();
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        referralSeed = new ReferralSeed(postgres.getJdbcUrl());
        businessId = seed.business("Chez Awa", "ACTIVE");
        locationId = seed.location(businessId, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        var tokens = new AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock);
        adminManager = tokens.bearerWith(Set.of(Permission.REFERRAL_READ, Permission.REFERRAL_MANAGE));
        adminReader = tokens.bearerWith(Set.of(Permission.REFERRAL_READ));
    }

    protected UUID newCustomer(String firstName) {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22377" + PHONES.incrementAndGet()), Instant.now());
        account.updateProfile(firstName + " Traore", null);
        return accounts.save(account).id();
    }

    protected String bearer(UUID customerId) {
        return "Bearer " + tokenService.issueAccessToken(customerId, ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(30));
    }

    protected UUID orderOf(UUID customerId, String status) {
        return seed.order(customerId, businessId, locationId, "AMS-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase(), status);
    }

    protected UUID deliveredOrderOf(UUID customerId, long foodSubtotal) {
        var order = orderOf(customerId, "READY_FOR_PICKUP");
        referralSeed.markDelivered(order, foodSubtotal);
        return order;
    }

    protected UUID inviterWithDeliveredOrder(String firstName) {
        var inviter = newCustomer(firstName);
        deliveredOrderOf(inviter, 5_000);
        return inviter;
    }

    protected JsonNode body(ResultActions result) throws Exception {
        return objectMapper.readTree(result.andReturn().getResponse().getContentAsString());
    }

    protected ResultActions getAs(String authorization, String path) throws Exception {
        return mockMvc.perform(get(path).header("Authorization", authorization));
    }

    protected ResultActions postAs(String authorization, String path, String json) throws Exception {
        return mockMvc.perform(post(path).header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON).content(json));
    }

    protected ResultActions putAs(String authorization, String path, String json) throws Exception {
        return mockMvc.perform(put(path).header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON).content(json));
    }

    protected JsonNode createInvitation(UUID inviter) throws Exception {
        return body(postAs(bearer(inviter), CUSTOMER + "/invitation", "").andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.status().is2xxSuccessful()));
    }

    protected ResultActions attach(UUID friend, String token) throws Exception {
        return postAs(bearer(friend), CUSTOMER + "/attach", "{\"token\":\"%s\"}".formatted(token));
    }

    protected UUID attachedReferral(UUID friend, String token) throws Exception {
        var response = body(attach(friend, token).andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.status().isOk()));
        return UUID.fromString(response.get("referralId").asText());
    }

    protected void enablePolicies() throws Exception {
        savePolicy("INVITER", true, 1_000, 3_000, 30);
        savePolicy("INVITEE", true, 500, 2_000, 14);
    }

    protected void savePolicy(String side, boolean enabled, long value, long minimumOrder, int validDays) throws Exception {
        putAs(adminManager, ADMIN + "/referral-reward-policy/" + side,
            "{\"enabled\":%s,\"kind\":\"FIXED\",\"value\":%d,\"minimumOrderMinorUnits\":%d,\"validDays\":%d}"
                .formatted(enabled, value, minimumOrder, validDays))
            .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.status().isOk());
    }

    protected void await(BooleanSupplier condition) {
        var deadline = System.nanoTime() + Duration.ofSeconds(15).toNanos();
        while (System.nanoTime() < deadline) {
            if (condition.getAsBoolean()) {
                return;
            }
            try {
                Thread.sleep(50);
            } catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
                throw new IllegalStateException(interrupted);
            }
        }
        throw new AssertionError("condition not met in time");
    }
}
