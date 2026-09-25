package com.amansi.customeridentity.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.sharedkernel.TenantId;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.dao.InvalidDataAccessApiUsageException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
@Import(CustomerScopedAspectIntegrationTests.ProbeConfig.class)
class CustomerScopedAspectIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
        registry.add("spring.datasource.hikari.maximum-pool-size", () -> "1");
    }

    @TestConfiguration
    static class ProbeConfig {

        @Bean
        CustomerProbe customerProbe(JdbcTemplate jdbc) {
            return new CustomerProbe(jdbc);
        }
    }

    public static class CustomerProbe {

        private final JdbcTemplate jdbc;

        public CustomerProbe(JdbcTemplate jdbc) {
            this.jdbc = jdbc;
        }

        @CustomerScoped
        @Transactional
        public String scopedSetting() {
            return setting();
        }

        @CustomerScoped
        @Transactional(readOnly = true)
        public String scopedReadOnlySetting() {
            return setting();
        }

        @CustomerScoped
        public String scopedWithoutTransaction() {
            return "ran";
        }

        @CustomerScoped
        public String scopedFailing() {
            throw new IllegalArgumentException("probe failure");
        }

        @CustomerScoped
        @Transactional
        public void insertTwoActiveCarts(UUID customerId) {
            for (int attempt = 0; attempt < 2; attempt++) {
                jdbc.update(
                    "insert into cartordering.cart (id, customer_id, business_id, location_id, status, created_at, updated_at) values (?, ?, ?, ?, 'ACTIVE', now(), now())",
                    UUID.randomUUID(), customerId, UUID.randomUUID(), UUID.randomUUID());
            }
        }

        public String setting() {
            return jdbc.queryForObject("select coalesce(current_setting('app.customer_id', true), '')", String.class);
        }
    }

    @Autowired
    CustomerProbe probe;

    @Autowired
    PlatformTransactionManager transactionManager;

    @Autowired
    JdbcTemplate jdbc;

    @AfterEach
    void clearContexts() {
        AuthenticatedActorContext.clear();
        TenantContext.clear();
    }

    private static void actAs(UUID accountId, ActorType type) {
        actAs(accountId, type, TokenPurpose.ACCESS);
    }

    private static void actAs(UUID accountId, ActorType type, TokenPurpose purpose) {
        AuthenticatedActorContext.set(new AuthenticatedToken(accountId, type, purpose));
    }

    @Test
    void theCustomerSettingHoldsTheAuthenticatedCustomersIdWhileTheCallRuns() {
        var customer = UUID.randomUUID();
        actAs(customer, ActorType.CUSTOMER);

        assertThat(probe.scopedSetting()).isEqualTo(customer.toString());
    }

    @Test
    void itAlsoWorksInAReadOnlyTransaction() {
        var customer = UUID.randomUUID();
        actAs(customer, ActorType.CUSTOMER);

        assertThat(probe.scopedReadOnlySetting()).isEqualTo(customer.toString());
    }

    @Test
    void theSettingIsEmptyBeforeAndAfterInASeparateTransaction() {
        var customer = UUID.randomUUID();
        actAs(customer, ActorType.CUSTOMER);
        probe.scopedSetting();

        assertThat(probe.setting()).isEmpty();
    }

    @Test
    void thePreviousValueIsRestoredAfterTheCallInsideAnOuterTransaction() {
        var customer = UUID.randomUUID();
        actAs(customer, ActorType.CUSTOMER);
        var outer = new TransactionTemplate(transactionManager);

        var afterwards = outer.execute(status -> {
            jdbc.queryForObject("select set_config('app.customer_id', 'previous', true)", String.class);
            probe.scopedSetting();
            return probe.setting();
        });

        assertThat(afterwards).isEqualTo("previous");
    }

    @Test
    void thePreviousValueIsRestoredEvenWhenTheCallFails() {
        var customer = UUID.randomUUID();
        actAs(customer, ActorType.CUSTOMER);
        var outer = new TransactionTemplate(transactionManager);

        var afterwards = outer.execute(status -> {
            try {
                probe.scopedFailing();
            } catch (IllegalArgumentException expected) {
                return probe.setting();
            }
            throw new AssertionError("the probe should have failed");
        });

        assertThat(afterwards).isEmpty();
    }

    @Test
    void itIsRefusedWithoutATransaction() {
        actAs(UUID.randomUUID(), ActorType.CUSTOMER);

        assertThatThrownBy(() -> probe.scopedWithoutTransaction()).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void itIsRefusedInsideATenantContext() {
        actAs(UUID.randomUUID(), ActorType.CUSTOMER);
        TenantContext.set(TenantId.generate());

        assertThatThrownBy(() -> probe.scopedSetting()).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void itIsRefusedWithoutAnAuthenticatedActor() {
        assertThatThrownBy(() -> probe.scopedSetting()).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void itIsRefusedForAnActorThatIsNotACustomer() {
        actAs(UUID.randomUUID(), ActorType.VENDOR_STAFF);

        assertThatThrownBy(() -> probe.scopedSetting()).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void itIsRefusedForACustomerTokenThatIsNotAnAccessToken() {
        actAs(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.PHONE_VERIFICATION);

        assertThatThrownBy(() -> probe.scopedSetting()).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void aDatabaseFailureInsideTheCallSurfacesAsItselfNotAsAnAbortedTransaction() {
        var customer = UUID.randomUUID();
        actAs(customer, ActorType.CUSTOMER);

        assertThatThrownBy(() -> probe.insertTwoActiveCarts(customer))
            .isInstanceOf(DataIntegrityViolationException.class)
            .isNotInstanceOf(InvalidDataAccessApiUsageException.class)
            .hasMessageNotContaining("aborted");
    }
}
