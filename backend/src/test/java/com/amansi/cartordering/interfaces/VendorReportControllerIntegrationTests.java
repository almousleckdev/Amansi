package com.amansi.cartordering.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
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
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Clock;
import java.time.Duration;
import java.time.ZoneOffset;
import java.util.UUID;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class VendorReportControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String SALES = "/api/v1/vendor/analytics/sales";
    private static final String CUSTOMERS = "/api/v1/vendor/analytics/customers";
    private static final String EARNINGS = "/api/v1/vendor/finance/earnings";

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

    StorefrontSeed seed;
    ReportScenario scenario;
    String owner;

    private String tokenOf(UUID staffAccountId) {
        return "Bearer " + tokenService.issueAccessToken(
            staffAccountId, ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void seedScenario() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new ReportScenario(seed);
        owner = tokenOf(seed.staffAccount(scenario.businessA, "OWNER"));
    }

    @Test
    void salesCountOnlyPaidOrdersThatWereNotCancelledOfTheRestaurant() throws Exception {
        mockMvc.perform(get(SALES).param("from", "2026-09-24").param("to", "2026-09-26").header("Authorization", owner))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.currency").value("XOF"))
            .andExpect(jsonPath("$.period.days").value(3))
            .andExpect(jsonPath("$.current.orders").value(4))
            .andExpect(jsonPath("$.delivery.orders").value(4))
            .andExpect(jsonPath("$.delivery.foodSales").value(15000))
            .andExpect(jsonPath("$.table.orders").value(0))
            .andExpect(jsonPath("$.current.foodSales").value(15000))
            .andExpect(jsonPath("$.current.averageOrder").value(3750))
            .andExpect(jsonPath("$.current.serviceFees").value(3000))
            .andExpect(jsonPath("$.current.deliveryFees").value(3200))
            .andExpect(jsonPath("$.current.refundedOrders").value(1))
            .andExpect(jsonPath("$.current.refundedFoodSales").value(4000))
            .andExpect(jsonPath("$.current.grossFoodSales").value(19000));
    }

    @Test
    void salesAreComparedWithThePeriodJustBefore() throws Exception {
        mockMvc.perform(get(SALES).param("from", "2026-09-24").param("to", "2026-09-26").header("Authorization", owner))
            .andExpect(jsonPath("$.previous.orders").value(1))
            .andExpect(jsonPath("$.previous.foodSales").value(2000));
    }

    @Test
    void everyDayOfThePeriodIsListedEvenWithoutSales() throws Exception {
        mockMvc.perform(get(SALES).param("from", "2026-09-23").param("to", "2026-09-26").header("Authorization", owner))
            .andExpect(jsonPath("$.daily", hasSize(4)))
            .andExpect(jsonPath("$.daily[0].date").value("2026-09-23"))
            .andExpect(jsonPath("$.daily[0].orders").value(0))
            .andExpect(jsonPath("$.daily[1].orders").value(1))
            .andExpect(jsonPath("$.daily[1].foodSales").value(5000))
            .andExpect(jsonPath("$.daily[2].refundedFoodSales").value(4000))
            .andExpect(jsonPath("$.daily[3].orders").value(2));
    }

    @Test
    void salesListTheBestSellingDishesAndTheBusiestHours() throws Exception {
        mockMvc.perform(get(SALES).param("from", "2026-09-24").param("to", "2026-09-26").header("Authorization", owner))
            .andExpect(jsonPath("$.topProducts", hasSize(1)))
            .andExpect(jsonPath("$.topProducts[0].name").value("Riz gras"))
            .andExpect(jsonPath("$.topProducts[0].quantity").value(7))
            .andExpect(jsonPath("$.topProducts[0].foodSales").value(15000))
            .andExpect(jsonPath("$.hourly[?(@.weekday == 4 && @.hour == 10)].orders").value(1))
            .andExpect(jsonPath("$.locations", hasSize(1)))
            .andExpect(jsonPath("$.locations[0].orders").value(4));
    }

    @Test
    void theDefaultPeriodIsTheLastThirtyDays() throws Exception {
        mockMvc.perform(get(SALES).header("Authorization", owner))
            .andExpect(jsonPath("$.period.from").value("2026-08-28"))
            .andExpect(jsonPath("$.period.to").value("2026-09-26"))
            .andExpect(jsonPath("$.period.days").value(30));
    }

    @Test
    void aBadPeriodIsRefused() throws Exception {
        mockMvc.perform(get(SALES).param("from", "2026-09-26").param("to", "2026-09-24").header("Authorization", owner))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get(SALES).param("from", "2025-01-01").param("to", "2026-09-24").header("Authorization", owner))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get(SALES).param("from", "2026-09-24").header("Authorization", owner))
            .andExpect(status().isBadRequest());
    }

    @Test
    void customersAreSplitIntoNewAndReturning() throws Exception {
        mockMvc.perform(get(CUSTOMERS).param("from", "2026-09-24").param("to", "2026-09-26").header("Authorization", owner))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.current.unique").value(3))
            .andExpect(jsonPath("$.current.newCustomers").value(2))
            .andExpect(jsonPath("$.current.returning").value(1))
            .andExpect(jsonPath("$.previous.unique").value(1))
            .andExpect(jsonPath("$.previous.newCustomers").value(1))
            .andExpect(jsonPath("$.orders").value(4))
            .andExpect(jsonPath("$.ordersPerCustomer").value(1.3333333333333333));
    }

    @Test
    void customersAreCountedPerDayAndByHowOftenTheyOrdered() throws Exception {
        mockMvc.perform(get(CUSTOMERS).param("from", "2026-09-24").param("to", "2026-09-26").header("Authorization", owner))
            .andExpect(jsonPath("$.daily", hasSize(3)))
            .andExpect(jsonPath("$.daily[0].newCustomers").value(1))
            .andExpect(jsonPath("$.daily[1].returningCustomers").value(1))
            .andExpect(jsonPath("$.daily[2].newCustomers").value(1))
            .andExpect(jsonPath("$.daily[2].returningCustomers").value(1))
            .andExpect(jsonPath("$.frequency[0].label").value("1"))
            .andExpect(jsonPath("$.frequency[0].customers").value(2))
            .andExpect(jsonPath("$.frequency[1].label").value("2"))
            .andExpect(jsonPath("$.frequency[1].customers").value(1))
            .andExpect(jsonPath("$.frequency[2].customers").value(0))
            .andExpect(jsonPath("$.frequency[3].customers").value(0));
    }

    @Test
    void customersNeverExposeWhoTheyAre() throws Exception {
        var body = mockMvc.perform(get(CUSTOMERS).header("Authorization", owner)).andReturn().getResponse().getContentAsString();

        org.assertj.core.api.Assertions.assertThat(body)
            .doesNotContain(scenario.customerOne.toString())
            .doesNotContain(scenario.customerTwo.toString())
            .doesNotContain(scenario.customerThree.toString());
    }

    @Test
    void earningsShowTheLifetimeFiguresNextToThePeriod() throws Exception {
        mockMvc.perform(get(EARNINGS).param("from", "2026-09-24").param("to", "2026-09-26").header("Authorization", owner))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.current.foodSales").value(15000))
            .andExpect(jsonPath("$.current.grossFoodSales").value(19000))
            .andExpect(jsonPath("$.current.refundedFoodSales").value(4000))
            .andExpect(jsonPath("$.lifetime.orders").value(5))
            .andExpect(jsonPath("$.lifetime.foodSales").value(17000))
            .andExpect(jsonPath("$.lifetime.refundedFoodSales").value(4000))
            .andExpect(jsonPath("$.lifetime.grossFoodSales").value(21000));
    }

    @Test
    void anotherRestaurantNeverSeesTheFiguresOfThisOne() throws Exception {
        var bakary = tokenOf(seed.staffAccount(scenario.businessB, "OWNER"));

        mockMvc.perform(get(SALES).param("from", "2026-09-01").param("to", "2026-09-30").header("Authorization", bakary))
            .andExpect(jsonPath("$.current.orders").value(1))
            .andExpect(jsonPath("$.current.foodSales").value(9999))
            .andExpect(jsonPath("$.topProducts[0].quantity").value(1))
            .andExpect(jsonPath("$.locations[0].id").value(scenario.locationB.toString()));
    }

    @Test
    void onlyStaffWhoCanReadFinanceSeeTheFigures() throws Exception {
        var manager = tokenOf(seed.staffAccount(scenario.businessA, "MANAGER"));
        var staff = tokenOf(seed.staffAccount(scenario.businessA, "STAFF"));

        mockMvc.perform(get(SALES).header("Authorization", manager)).andExpect(status().isOk());
        mockMvc.perform(get(SALES).header("Authorization", staff)).andExpect(status().isForbidden());
        mockMvc.perform(get(CUSTOMERS).header("Authorization", staff)).andExpect(status().isForbidden());
        mockMvc.perform(get(EARNINGS).header("Authorization", staff)).andExpect(status().isForbidden());
        mockMvc.perform(get(SALES)).andExpect(status().isUnauthorized());
    }
}
