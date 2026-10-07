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
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Set;
import java.util.UUID;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class AdminOrderControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String ORDERS = "/api/v1/admin/orders";
    private static final Instant EARLIER = Instant.parse("2026-09-26T10:00:00Z");
    private static final Instant LATER = Instant.parse("2026-09-26T11:00:00Z");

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
    UUID customer;
    UUID businessA;
    UUID businessB;
    UUID locationA;
    UUID locationB;
    UUID productA;
    String reader;

    @BeforeEach
    void seedOrders() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        customer = UUID.randomUUID();
        businessA = seed.business("Chez Awa", "ACTIVE");
        businessB = seed.business("Maison Kone", "ACTIVE");
        locationA = seed.location(businessA, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        locationB = seed.location(businessB, "Kone ACI", 12.6392, -8.0029, "OPEN", 10000);
        productA = seed.product(businessA, seed.category("Mains", "ACTIVE"), "Riz gras", 2500, "ACTIVE");
        reader = adminToken(adminWith(Set.of(Permission.ORDER_READ)));
    }

    private AdminUser adminWith(Set<Permission> permissions) {
        var suffix = UUID.randomUUID().toString().substring(0, 8);
        var role = Role.create("ORDERS-" + suffix, "test role", clock.instant());
        permissions.forEach(role::grantPermission);
        roleRepository.save(role);
        var admin = AdminUser.create("admin-" + suffix, passwordEncoder.encode("Correct-password1"), clock.instant());
        admin.assignRole(role.id());
        adminUserRepository.save(admin);
        return admin;
    }

    private String tokenFor(UUID accountId, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(accountId, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private String adminToken(AdminUser admin) {
        return tokenFor(admin.id(), ActorType.PLATFORM_ADMIN);
    }

    private UUID order(UUID business, UUID location, String reference, String status, Instant placedAt) {
        return seed.orderWithTotal(customer, business, location, reference, status, 6890, placedAt);
    }

    @Test
    void everyRouteRequiresAnAdminTokenWithTheOrderReadPermission() throws Exception {
        var id = order(businessA, locationA, "AMS-AUTH0001", "PLACED", EARLIER);
        var customerToken = tokenFor(customer, ActorType.CUSTOMER);
        var withoutPermission = adminToken(adminWith(Set.of(Permission.AUDIT_LOG_READ)));

        mockMvc.perform(get(ORDERS)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(ORDERS + "/" + id)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(ORDERS).header("Authorization", customerToken)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(ORDERS).header("Authorization", withoutPermission))
            .andExpect(status().isForbidden())
            .andExpect(jsonPath("$.code").value("AUTHORIZATION_DENIED"));
        mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", withoutPermission))
            .andExpect(status().isForbidden());
    }

    @Test
    void listsOrdersOfEveryBusinessNewestFirstIncludingUnpaidOnes() throws Exception {
        order(businessA, locationA, "AMS-OLDER001", "PLACED", EARLIER);
        order(businessB, locationB, "AMS-NEWER001", "PENDING_PAYMENT", LATER);

        mockMvc.perform(get(ORDERS).header("Authorization", reader))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(2))
            .andExpect(jsonPath("$.items", hasSize(2)))
            .andExpect(jsonPath("$.items[0].order.reference").value("AMS-NEWER001"))
            .andExpect(jsonPath("$.items[0].order.status").value("PENDING_PAYMENT"))
            .andExpect(jsonPath("$.items[1].order.reference").value("AMS-OLDER001"))
            .andExpect(jsonPath("$.items[0].customerId").value(customer.toString()));
    }

    @Test
    void filtersByOneOrSeveralStatuses() throws Exception {
        order(businessA, locationA, "AMS-PLACED01", "PLACED", EARLIER);
        order(businessA, locationA, "AMS-CANCEL01", "CANCELLED", EARLIER);
        order(businessA, locationA, "AMS-READY001", "READY_FOR_PICKUP", EARLIER);

        mockMvc.perform(get(ORDERS).param("status", "CANCELLED").header("Authorization", reader))
            .andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].order.reference").value("AMS-CANCEL01"));
        mockMvc.perform(get(ORDERS).param("status", "PLACED,READY_FOR_PICKUP").header("Authorization", reader))
            .andExpect(jsonPath("$.total").value(2));
    }

    @Test
    void filtersByTheDayTheOrderWasPlacedIncludingTheLastDay() throws Exception {
        order(businessA, locationA, "AMS-DAYONE01", "PLACED", Instant.parse("2026-09-01T08:00:00Z"));
        order(businessA, locationA, "AMS-DAYTWO01", "PLACED", Instant.parse("2026-09-02T23:30:00Z"));
        order(businessA, locationA, "AMS-DAYTHR01", "PLACED", Instant.parse("2026-09-03T00:10:00Z"));

        mockMvc.perform(get(ORDERS).param("from", "2026-09-02").param("to", "2026-09-02").header("Authorization", reader))
            .andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].order.reference").value("AMS-DAYTWO01"));
        mockMvc.perform(get(ORDERS).param("from", "2026-09-02").header("Authorization", reader))
            .andExpect(jsonPath("$.total").value(2));
        mockMvc.perform(get(ORDERS).param("to", "2026-09-01").header("Authorization", reader))
            .andExpect(jsonPath("$.total").value(1));
    }

    @Test
    void aDateRangeThatEndsBeforeItStartsIsRejected() throws Exception {
        mockMvc.perform(get(ORDERS).param("from", "2026-09-05").param("to", "2026-09-01").header("Authorization", reader))
            .andExpect(status().isBadRequest());
    }

    @Test
    void anUnknownStatusIsRejected() throws Exception {
        mockMvc.perform(get(ORDERS).param("status", "SHIPPED").header("Authorization", reader))
            .andExpect(status().isBadRequest());
    }

    @Test
    void searchesByReferenceOrRestaurantNameIgnoringCase() throws Exception {
        order(businessA, locationA, "AMS-FIND0001", "PLACED", EARLIER);
        order(businessA, locationA, "AMS-OTHER001", "PLACED", LATER);

        mockMvc.perform(get(ORDERS).param("search", "find0001").header("Authorization", reader))
            .andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].order.reference").value("AMS-FIND0001"));
        mockMvc.perform(get(ORDERS).param("search", "chez awa").header("Authorization", reader))
            .andExpect(jsonPath("$.total").value(2));
    }

    @Test
    void aSearchTextIsNeverTreatedAsAPattern() throws Exception {
        order(businessA, locationA, "AMS-LITERAL1", "PLACED", EARLIER);

        mockMvc.perform(get(ORDERS).param("search", "%").header("Authorization", reader))
            .andExpect(jsonPath("$.total").value(0));
        mockMvc.perform(get(ORDERS).param("search", "AMS_LITERAL1").header("Authorization", reader))
            .andExpect(jsonPath("$.total").value(0));
    }

    @Test
    void pagesTheResult() throws Exception {
        order(businessA, locationA, "AMS-PAGE0001", "PLACED", EARLIER);
        order(businessA, locationA, "AMS-PAGE0002", "PLACED", LATER);

        mockMvc.perform(get(ORDERS).param("size", "1").param("page", "1").header("Authorization", reader))
            .andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].order.reference").value("AMS-PAGE0001"))
            .andExpect(jsonPath("$.total").value(2));
    }

    @Test
    void showsTheFullOrderWithItsLinesAndTheCancelReason() throws Exception {
        var id = order(businessA, locationA, "AMS-DETAIL01", "CANCELLED", EARLIER);
        seed.orderLine(id, businessA, productA, 2, 2500);

        mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", reader))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.order.id").value(id.toString()))
            .andExpect(jsonPath("$.order.business.id").value(businessA.toString()))
            .andExpect(jsonPath("$.order.lines", hasSize(1)))
            .andExpect(jsonPath("$.order.lines[0].quantity").value(2))
            .andExpect(jsonPath("$.order.total.amountMinorUnits").value(6890))
            .andExpect(jsonPath("$.order.delivery.recipientName").value("Awa Traore"))
            .andExpect(jsonPath("$.customerId").value(customer.toString()))
            .andExpect(jsonPath("$.driverFee").value(150))
            .andExpect(jsonPath("$.order.driverFee").doesNotExist());
    }

    @Test
    void anUnknownOrderIsNotFound() throws Exception {
        mockMvc.perform(get(ORDERS + "/" + UUID.randomUUID()).header("Authorization", reader))
            .andExpect(status().isNotFound());
    }
}
