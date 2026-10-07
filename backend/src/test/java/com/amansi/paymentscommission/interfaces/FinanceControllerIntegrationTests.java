package com.amansi.paymentscommission.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.Role;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.ReportScenario;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Clock;
import java.time.Duration;
import java.time.ZoneOffset;
import java.util.Set;
import java.util.UUID;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class FinanceControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String VENDOR = "/api/v1/vendor/finance/transactions";
    private static final String ADMIN = "/api/v1/admin/finance/transactions";

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(ReportScenario.NOON, ZoneOffset.UTC);
        }
    }

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    @Autowired
    AdminUserRepository adminUserRepository;

    @Autowired
    RoleRepository roleRepository;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Autowired
    Clock clock;

    StorefrontSeed seed;
    ReportScenario scenario;
    String owner;
    String accountant;

    @BeforeEach
    void seedScenario() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new ReportScenario(seed);
        owner = "Bearer " + tokenService.issueAccessToken(
            seed.staffAccount(scenario.businessA, "OWNER"), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS,
            Duration.ofMinutes(15));
        accountant = adminToken(Set.of(Permission.FINANCE_READ));
    }

    private String adminToken(Set<Permission> permissions) {
        var suffix = UUID.randomUUID().toString().substring(0, 8);
        var role = Role.create("FINANCE-" + suffix, "test role", clock.instant());
        permissions.forEach(role::grantPermission);
        roleRepository.save(role);
        var admin = AdminUser.create("admin-" + suffix, passwordEncoder.encode("Correct-password1"), clock.instant());
        admin.assignRole(role.id());
        adminUserRepository.save(admin);
        return "Bearer " + tokenService.issueAccessToken(
            admin.id(), ActorType.PLATFORM_ADMIN, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @Test
    void aRestaurantSeesItsOwnPaymentsNewestFirstWithItsShareOfEach() throws Exception {
        mockMvc.perform(get(VENDOR).param("from", "2026-09-24").param("to", "2026-09-26").header("Authorization", owner))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.currency").value("XOF"))
            .andExpect(jsonPath("$.total").value(3))
            .andExpect(jsonPath("$.items", hasSize(3)))
            .andExpect(jsonPath("$.items[0].orderReference").value("AMS-THREE"))
            .andExpect(jsonPath("$.items[0].status").value("REFUNDED"))
            .andExpect(jsonPath("$.items[1].orderReference").value("AMS-TWO"))
            .andExpect(jsonPath("$.items[1].charged").value(4550))
            .andExpect(jsonPath("$.items[1].restaurantShare").value(3000))
            .andExpect(jsonPath("$.items[1].serviceFee").value(750))
            .andExpect(jsonPath("$.items[1].deliveryFee").value(800))
            .andExpect(jsonPath("$.items[2].orderReference").value("AMS-ONE"));
    }

    @Test
    void theTotalsCountWhatWasCollectedAndWhatWasGivenBack() throws Exception {
        mockMvc.perform(get(VENDOR).param("from", "2026-09-24").param("to", "2026-09-26").header("Authorization", owner))
            .andExpect(jsonPath("$.totals.collectedCount").value(3))
            .andExpect(jsonPath("$.totals.collectedAmount").value(16650))
            .andExpect(jsonPath("$.totals.refundedCount").value(1))
            .andExpect(jsonPath("$.totals.refundedAmount").value(5550));
    }

    @Test
    void aRestaurantNeverSeesPaymentsThatNeverCompletedOrOfOthers() throws Exception {
        mockMvc.perform(get(VENDOR).param("status", "FAILED").header("Authorization", owner))
            .andExpect(jsonPath("$.items", hasSize(0)));
        mockMvc.perform(get(VENDOR).param("status", "CAPTURED").param("from", "2026-09-01").param("to", "2026-09-30")
                .header("Authorization", owner))
            .andExpect(jsonPath("$.items", hasSize(2)));
    }

    @Test
    void anUnknownStatusIsRefused() throws Exception {
        mockMvc.perform(get(VENDOR).param("status", "LOST").header("Authorization", owner))
            .andExpect(status().isBadRequest());
    }

    @Test
    void staffWithoutFinanceAccessCannotSeePayments() throws Exception {
        var staff = "Bearer " + tokenService.issueAccessToken(
            seed.staffAccount(scenario.businessA, "STAFF"), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS,
            Duration.ofMinutes(15));

        mockMvc.perform(get(VENDOR).header("Authorization", staff)).andExpect(status().isForbidden());
        mockMvc.perform(get(VENDOR)).andExpect(status().isUnauthorized());
    }

    @Test
    void theAdminSeesEveryRestaurantsPaymentsIncludingTheFailedOnes() throws Exception {
        mockMvc.perform(get(ADMIN).param("from", "2026-09-01").param("to", "2027-06-30").header("Authorization", accountant))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items", hasSize(4)))
            .andExpect(jsonPath("$.items[?(@.orderReference == 'AMS-ONE')].businessName").value("Chez Awa"))
            .andExpect(jsonPath("$.items[?(@.orderReference == 'AMS-ONE')].providerReference").value("pi_one"));
    }

    @Test
    void theAdminCanFilterRefunds() throws Exception {
        mockMvc.perform(get(ADMIN).param("status", "REFUND_PENDING,REFUNDED,REFUND_FAILED")
                .param("from", "2026-09-01").param("to", "2026-09-30").header("Authorization", accountant))
            .andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].status").value("REFUNDED"))
            .andExpect(jsonPath("$.totals.refundsFailed").value(0));
    }

    @Test
    void financeAccessIsRequiredForTheAdminLedger() throws Exception {
        var analyst = adminToken(Set.of(Permission.ANALYTICS_READ));

        mockMvc.perform(get(ADMIN).header("Authorization", analyst)).andExpect(status().isForbidden());
        mockMvc.perform(get(ADMIN)).andExpect(status().isUnauthorized());
    }
}
