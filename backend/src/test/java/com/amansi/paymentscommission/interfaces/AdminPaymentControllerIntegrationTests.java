package com.amansi.paymentscommission.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.paymentscommission.application.PaymentAdminService;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.AuditLogService;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.AuditLogFilter;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.Role;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.testsupport.FakePaymentProvider;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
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
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorCompletionService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class AdminPaymentControllerIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @Container
    static GenericContainer<?> redis = new GenericContainer<>(DockerImageName.parse("redis:7-alpine"))
        .withExposedPorts(6379);

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
        registry.add("spring.data.redis.host", redis::getHost);
        registry.add("spring.data.redis.port", () -> redis.getMappedPort(6379));
    }

    @TestConfiguration
    static class FixedNoonWithFakeProvider {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(Instant.parse("2026-09-26T12:00:00Z"), ZoneOffset.UTC);
        }

        @Bean
        @Primary
        FakePaymentProvider fakePaymentProvider() {
            return new FakePaymentProvider();
        }
    }

    private static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");
    private static final String PAYMENTS = "/api/v1/admin/payments";

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    @Autowired
    FakePaymentProvider provider;

    @Autowired
    AdminUserRepository adminUserRepository;

    @Autowired
    RoleRepository roleRepository;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Autowired
    AuditLogService auditLogService;

    @Autowired
    Clock clock;

    @Autowired
    PaymentAdminService paymentAdminService;

    @Autowired
    PaymentSystemRepository system;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    UUID customer;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        provider.reset();
        customer = UUID.randomUUID();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
    }

    @AfterEach
    void clearActor() {
        AdminActorContext.clear();
    }

    private AdminUser adminWith(Set<Permission> permissions) {
        var suffix = UUID.randomUUID().toString().substring(0, 8);
        var role = Role.create("PAYMENTS-" + suffix, "test role", clock.instant());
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

    private UUID seededPayment(String reference, String status) {
        var order = seed.orderWithTotal(customer, business, location, "AMS-" + reference, "CANCELLED", 6890, NOON);
        return seed.payment(order, customer, business, status, reference);
    }

    private List<UUID> retryAuditActors(AdminUser reader, String resourceId) {
        AdminActorContext.set(new ResolvedAdminActor(reader.id(), Set.of(Permission.AUDIT_LOG_READ)));
        try {
            return auditLogService.search(new AuditLogFilter(null, "PAYMENT_REFUND_RETRY", "PAYMENT", null, null, null), 0, 100)
                .entries().stream()
                .filter(view -> resourceId.equals(view.entry().resourceId()))
                .map(view -> view.entry().actorId())
                .toList();
        } finally {
            AdminActorContext.clear();
        }
    }

    @Test
    void everyAdminRouteRequiresAnAdminTokenWithThePaymentRefundPermission() throws Exception {
        var paymentId = seededPayment("pi_auth", "REFUND_FAILED");
        var customerToken = tokenFor(customer, ActorType.CUSTOMER);
        var withoutPermission = adminToken(adminWith(Set.of(Permission.AUDIT_LOG_READ)));

        mockMvc.perform(get(PAYMENTS).param("status", "REFUND_FAILED")).andExpect(status().isUnauthorized());
        mockMvc.perform(get(PAYMENTS).param("status", "REFUND_FAILED").header("Authorization", customerToken))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(post(PAYMENTS + "/" + paymentId + "/refund")).andExpect(status().isUnauthorized());
        mockMvc.perform(post(PAYMENTS + "/" + paymentId + "/refund").header("Authorization", customerToken))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(get(PAYMENTS).param("status", "REFUND_FAILED").header("Authorization", withoutPermission))
            .andExpect(status().isForbidden())
            .andExpect(jsonPath("$.code").value("AUTHORIZATION_DENIED"));
        mockMvc.perform(post(PAYMENTS + "/" + paymentId + "/refund").header("Authorization", withoutPermission))
            .andExpect(status().isForbidden());
    }

    @Test
    void listsOnlyRefundFailedPaymentsWhenAsked() throws Exception {
        var failed = seededPayment("pi_failed", "REFUND_FAILED");
        seededPayment("pi_refunded", "REFUNDED");
        seededPayment("pi_captured", "CAPTURED");
        var token = adminToken(adminWith(Set.of(Permission.PAYMENT_REFUND)));

        mockMvc.perform(get(PAYMENTS).param("status", "REFUND_FAILED").header("Authorization", token))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].id").value(failed.toString()))
            .andExpect(jsonPath("$.items[0].status").value("REFUND_FAILED"))
            .andExpect(jsonPath("$.items[0].amount.amountMinorUnits").value(6890))
            .andExpect(jsonPath("$.items[0].providerReference").value("pi_failed"))
            .andExpect(jsonPath("$.page").value(0))
            .andExpect(jsonPath("$.size").value(20))
            .andExpect(jsonPath("$.total").value(1));
    }

    @Test
    void retryingAFailedRefundRefundsAndWritesAnAuditEntry() throws Exception {
        var paymentId = seededPayment("pi_retry", "REFUND_FAILED");
        var admin = adminWith(Set.of(Permission.PAYMENT_REFUND));

        mockMvc.perform(post(PAYMENTS + "/" + paymentId + "/refund").header("Authorization", adminToken(admin)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.id").value(paymentId.toString()))
            .andExpect(jsonPath("$.status").value("REFUNDED"));

        AdminActorContext.set(new ResolvedAdminActor(admin.id(), Set.of(Permission.AUDIT_LOG_READ)));
        var entries = auditLogService.search(new AuditLogFilter(null, "PAYMENT_REFUND_RETRY", "PAYMENT", null, null, null), 0, 100);
        assertThat(entries.entries())
            .filteredOn(view -> paymentId.toString().equals(view.entry().resourceId()))
            .extracting(view -> view.entry().actorId())
            .containsExactly(admin.id());
    }

    @Test
    void retryingAPaymentThatIsNotRefundFailedIsAConflictAndAnUnknownIdIsNotFound() throws Exception {
        var captured = seededPayment("pi_conflict", "CAPTURED");

        var admin = adminWith(Set.of(Permission.PAYMENT_REFUND));
        var unknown = UUID.randomUUID();

        mockMvc.perform(post(PAYMENTS + "/" + captured + "/refund").header("Authorization", adminToken(admin)))
            .andExpect(status().isConflict());
        mockMvc.perform(post(PAYMENTS + "/" + unknown + "/refund").header("Authorization", adminToken(admin)))
            .andExpect(status().isNotFound());

        assertThat(retryAuditActors(admin, captured.toString())).isEmpty();
        assertThat(retryAuditActors(admin, unknown.toString())).isEmpty();
        assertThat(provider.attemptedRefundKeys()).isEmpty();
    }

    @Test
    void aRetryThatFailsAgainKeepsThePaymentRefundFailed() throws Exception {
        var paymentId = seededPayment("pi_again", "REFUND_FAILED");
        var admin = adminWith(Set.of(Permission.PAYMENT_REFUND));
        provider.failRefunds(true);

        mockMvc.perform(post(PAYMENTS + "/" + paymentId + "/refund").header("Authorization", adminToken(admin)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("REFUND_FAILED"));

        assertThat(retryAuditActors(admin, paymentId.toString())).containsExactly(admin.id());
    }

    @Test
    void twoConcurrentRetriesIssueExactlyOneProviderRefund() throws Exception {
        var paymentId = seededPayment("pi_double", "REFUND_FAILED");
        var admin = adminWith(Set.of(Permission.PAYMENT_REFUND));
        var entered = new CountDownLatch(1);
        var release = new CountDownLatch(1);
        var first = new AtomicBoolean(true);
        provider.onRefundCreated(refund -> {
            if (first.getAndSet(false)) {
                entered.countDown();
                awaitQuietly(release);
            }
        });
        var pool = Executors.newFixedThreadPool(2);
        var completion = new ExecutorCompletionService<PaymentStatus>(pool);
        var start = new CountDownLatch(1);
        for (int i = 0; i < 2; i++) {
            completion.submit(() -> {
                start.await();
                AdminActorContext.set(new ResolvedAdminActor(admin.id(), Set.of(Permission.PAYMENT_REFUND)));
                try {
                    return paymentAdminService.retryRefund(paymentId).status();
                } finally {
                    AdminActorContext.clear();
                }
            });
        }
        start.countDown();

        assertThat(entered.await(30, TimeUnit.SECONDS)).isTrue();
        var loser = completion.poll(30, TimeUnit.SECONDS);
        assertThat(loser).isNotNull();
        assertThat(system.findById(paymentId).orElseThrow().status()).isEqualTo(PaymentStatus.REFUND_PENDING);
        release.countDown();
        var winner = completion.poll(30, TimeUnit.SECONDS);
        pool.shutdown();

        assertThat(causeOf(loser)).isInstanceOf(ConflictException.class);
        assertThat(winner.get(1, TimeUnit.SECONDS)).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(provider.attemptedRefundKeys()).containsExactly("refund-" + paymentId);
        assertThat(system.findById(paymentId).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(retryAuditActors(admin, paymentId.toString())).containsExactly(admin.id());
    }

    private static Throwable causeOf(Future<?> future) throws Exception {
        try {
            future.get(1, TimeUnit.SECONDS);
            return new AssertionError("the retry was expected to fail");
        } catch (ExecutionException failure) {
            return failure.getCause();
        }
    }

    private static void awaitQuietly(CountDownLatch latch) {
        try {
            latch.await(30, TimeUnit.SECONDS);
        } catch (InterruptedException interrupted) {
            Thread.currentThread().interrupt();
        }
    }
}
