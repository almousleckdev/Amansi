package com.amansi.cartordering.interfaces;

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
import com.jayway.jsonpath.JsonPath;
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
import java.util.List;
import java.time.Duration;
import java.time.ZoneOffset;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class AdminReportControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String BASE = "/api/v1/admin";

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
    String analyst;
    String accountant;

    @BeforeEach
    void seedScenario() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new ReportScenario(seed);
        analyst = adminToken(Set.of(Permission.ANALYTICS_READ));
        accountant = adminToken(Set.of(Permission.FINANCE_READ));
    }

    private String adminToken(Set<Permission> permissions) {
        var suffix = UUID.randomUUID().toString().substring(0, 8);
        var role = Role.create("REPORTS-" + suffix, "test role", clock.instant());
        permissions.forEach(role::grantPermission);
        roleRepository.save(role);
        var admin = AdminUser.create("admin-" + suffix, passwordEncoder.encode("Correct-password1"), clock.instant());
        admin.assignRole(role.id());
        adminUserRepository.save(admin);
        return "Bearer " + tokenService.issueAccessToken(
            admin.id(), ActorType.PLATFORM_ADMIN, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @Test
    void theOverviewAddsUpEveryRestaurant() throws Exception {
        mockMvc.perform(get(BASE + "/analytics/overview").param("from", "2026-09-24").param("to", "2026-09-26")
                .header("Authorization", analyst))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.current.orders").value(5))
            .andExpect(jsonPath("$.current.foodSales").value(24999))
            .andExpect(jsonPath("$.current.serviceFees").value(3750))
            .andExpect(jsonPath("$.current.driverFees").value(750))
            .andExpect(jsonPath("$.activeBusinesses").value(2))
            .andExpect(jsonPath("$.customers.unique").value(4))
            .andExpect(jsonPath("$.topBusinesses", hasSize(2)))
            .andExpect(jsonPath("$.topBusinesses[0].id").value(scenario.businessA.toString()))
            .andExpect(jsonPath("$.topBusinesses[0].foodSales").value(15000))
            .andExpect(jsonPath("$.topBusinesses[1].id").value(scenario.businessB.toString()));
    }

    @Test
    void theOverviewShowsHowManyOrdersAreInEachStep() throws Exception {
        mockMvc.perform(get(BASE + "/analytics/overview").header("Authorization", analyst))
            .andExpect(jsonPath("$.pipeline.PENDING_PAYMENT").value(1))
            .andExpect(jsonPath("$.pipeline.PLACED").value(5))
            .andExpect(jsonPath("$.pipeline.ACCEPTED").value(1))
            .andExpect(jsonPath("$.pipeline.PREPARING").value(0))
            .andExpect(jsonPath("$.pipeline.READY_FOR_PICKUP").value(0));
    }

    @Test
    void platformSalesRankRestaurantsAndDishes() throws Exception {
        mockMvc.perform(get(BASE + "/analytics/sales").param("from", "2026-09-24").param("to", "2026-09-26")
                .header("Authorization", analyst))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.businesses", hasSize(2)))
            .andExpect(jsonPath("$.topProducts[0].foodSales").exists())
            .andExpect(jsonPath("$.daily", hasSize(3)));
    }

    @Test
    void commissionsShowWhatThePlatformEarnedPerRestaurant() throws Exception {
        mockMvc.perform(get(BASE + "/finance/commissions").param("from", "2026-09-24").param("to", "2026-09-26")
                .header("Authorization", accountant))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.current.serviceFees").value(3750))
            .andExpect(jsonPath("$.current.driverFees").value(750))
            .andExpect(jsonPath("$.businesses[0].serviceFees").value(3000))
            .andExpect(jsonPath("$.businesses[0].driverFees").value(600))
            .andExpect(jsonPath("$.businesses[1].serviceFees").value(750))
            .andExpect(jsonPath("$.daily", hasSize(3)))
            .andExpect(jsonPath("$.daily[0].serviceFees").value(750))
            .andExpect(jsonPath("$.daily[0].driverFees").value(150))
            .andExpect(jsonPath("$.daily[1].serviceFees").value(1500))
            .andExpect(jsonPath("$.daily[1].driverFees").value(300))
            .andExpect(jsonPath("$.daily[2].serviceFees").value(1500))
            .andExpect(jsonPath("$.daily[1].deliveryFees").value(1600));
    }

    @Test
    void payoutsListWhatEachRestaurantIsOwedMostFirst() throws Exception {
        mockMvc.perform(get(BASE + "/finance/payouts").header("Authorization", accountant))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(2))
            .andExpect(jsonPath("$.items[0].id").value(scenario.businessA.toString()))
            .andExpect(jsonPath("$.items[0].grossFoodSales").value(21000))
            .andExpect(jsonPath("$.items[0].refundedFoodSales").value(4000))
            .andExpect(jsonPath("$.items[0].awaitingPayout").value(17000))
            .andExpect(jsonPath("$.items[0].orders").value(5))
            .andExpect(jsonPath("$.items[1].awaitingPayout").value(9999))
            .andExpect(jsonPath("$.awaitingPayoutTotal").value(26999));
    }

    @Test
    void aRestaurantPayoutShowsTheSameBalanceAsTheListAndSplitsItByLocation() throws Exception {
        var body = mockMvc.perform(get(BASE + "/finance/payouts/" + scenario.businessA).header("Authorization", accountant))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.currency").value("XOF"))
            .andExpect(jsonPath("$.balance.id").value(scenario.businessA.toString()))
            .andExpect(jsonPath("$.balance.grossFoodSales").value(21000))
            .andExpect(jsonPath("$.balance.refundedFoodSales").value(4000))
            .andExpect(jsonPath("$.balance.awaitingPayout").value(17000))
            .andExpect(jsonPath("$.balance.orders").value(5))
            .andReturn().getResponse().getContentAsString();

        List<Integer> awaiting = JsonPath.read(body, "$.locations[*].awaitingPayout");
        assertThat(awaiting.stream().mapToInt(Integer::intValue).sum()).isEqualTo(17000);
    }

    @Test
    void theOrdersBehindAPayoutMarkTheRefundedOnes() throws Exception {
        var body = mockMvc.perform(
                get(BASE + "/finance/payouts/" + scenario.businessA + "/orders").param("size", "100")
                    .header("Authorization", accountant))
            .andExpect(status().isOk())
            .andReturn().getResponse().getContentAsString();

        List<Integer> foodSales = JsonPath.read(body, "$.items[?(@.refunded == false)].foodSales");
        List<Integer> refunded = JsonPath.read(body, "$.items[?(@.refunded == true)].foodSales");
        assertThat(foodSales.stream().mapToInt(Integer::intValue).sum()).isEqualTo(17000);
        assertThat(refunded.stream().mapToInt(Integer::intValue).sum()).isEqualTo(4000);
        assertThat((Integer) JsonPath.read(body, "$.total")).isEqualTo(foodSales.size() + refunded.size());
    }

    @Test
    void aPayoutOrderPageIsPaged() throws Exception {
        mockMvc.perform(
                get(BASE + "/finance/payouts/" + scenario.businessA + "/orders").param("size", "2")
                    .header("Authorization", accountant))
            .andExpect(jsonPath("$.items", hasSize(2)))
            .andExpect(jsonPath("$.size").value(2));
    }

    @Test
    void aRestaurantWithoutPaidOrdersHasNoPayout() throws Exception {
        mockMvc.perform(get(BASE + "/finance/payouts/" + java.util.UUID.randomUUID()).header("Authorization", accountant))
            .andExpect(status().isNotFound());
    }

    @Test
    void payoutDetailsNeedTheFinancePermissionToo() throws Exception {
        mockMvc.perform(get(BASE + "/finance/payouts/" + scenario.businessA).header("Authorization", analyst))
            .andExpect(status().isForbidden());
        mockMvc.perform(get(BASE + "/finance/payouts/" + scenario.businessA + "/orders").header("Authorization", analyst))
            .andExpect(status().isForbidden());
    }

    @Test
    void analyticsAndFinanceNeedTheirOwnPermission() throws Exception {
        mockMvc.perform(get(BASE + "/analytics/overview").header("Authorization", accountant)).andExpect(status().isForbidden());
        mockMvc.perform(get(BASE + "/analytics/sales").header("Authorization", accountant)).andExpect(status().isForbidden());
        mockMvc.perform(get(BASE + "/finance/commissions").header("Authorization", analyst)).andExpect(status().isForbidden());
        mockMvc.perform(get(BASE + "/finance/payouts").header("Authorization", analyst)).andExpect(status().isForbidden());
        mockMvc.perform(get(BASE + "/analytics/overview")).andExpect(status().isUnauthorized());
    }

    @Test
    void aVendorTokenCannotReadPlatformReports() throws Exception {
        var vendor = "Bearer " + tokenService.issueAccessToken(
            seed.staffAccount(scenario.businessA, "OWNER"), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS,
            Duration.ofMinutes(15));

        mockMvc.perform(get(BASE + "/analytics/overview").header("Authorization", vendor))
            .andExpect(status().isUnauthorized());
    }
}
