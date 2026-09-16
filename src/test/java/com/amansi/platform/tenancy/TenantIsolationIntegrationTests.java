package com.amansi.platform.tenancy;

import com.amansi.sharedkernel.TenantId;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
@Import(ProbeServiceConfig.class)
class TenantIsolationIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void datasourceProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
        registry.add("spring.datasource.hikari.maximum-pool-size", () -> "1");
    }

    @Autowired
    JdbcTemplate jdbcTemplate;

    @Autowired
    PlatformTransactionManager transactionManager;

    @Autowired
    TenantScopedTransactionAspect tenantScopedTransactionAspect;

    @Autowired
    ProbeQueryService probeQueryService;

    TransactionTemplate transactionTemplate;
    TenantId tenantA;
    TenantId tenantB;

    @BeforeEach
    void setUp() {
        transactionTemplate = new TransactionTemplate(transactionManager);
        tenantA = TenantId.generate();
        tenantB = TenantId.generate();

        TenantContext.set(tenantA);
        transactionTemplate.executeWithoutResult(status -> {
            tenantScopedTransactionAspect.applyTenantContext();
            jdbcTemplate.update(
                "insert into tenant_isolation_probe (id, business_id, label) values (gen_random_uuid(), ?, 'A row')",
                tenantA.value());
        });
        TenantContext.clear();

        TenantContext.set(tenantB);
        transactionTemplate.executeWithoutResult(status -> {
            tenantScopedTransactionAspect.applyTenantContext();
            jdbcTemplate.update(
                "insert into tenant_isolation_probe (id, business_id, label) values (gen_random_uuid(), ?, 'B row')",
                tenantB.value());
        });
        TenantContext.clear();
    }

    @AfterEach
    void cleanUp() {
        TenantContext.set(tenantA);
        transactionTemplate.executeWithoutResult(status -> {
            tenantScopedTransactionAspect.applyTenantContext();
            jdbcTemplate.update("delete from tenant_isolation_probe");
        });

        TenantContext.set(tenantB);
        transactionTemplate.executeWithoutResult(status -> {
            tenantScopedTransactionAspect.applyTenantContext();
            jdbcTemplate.update("delete from tenant_isolation_probe");
        });

        TenantContext.clear();
    }

    @Test
    void queryWithoutTenantContextReturnsNoRows() {
        List<String> labels = jdbcTemplate.queryForList("select label from tenant_isolation_probe", String.class);

        assertThat(labels).isEmpty();
    }

    @Test
    void queryOnAPristineConnectionNeverGivenTenantContextReturnsNoRows() throws java.sql.SQLException {
        try (var connection = java.sql.DriverManager.getConnection(postgres.getJdbcUrl(), "amansi_app", "amansi_app");
             var statement = connection.createStatement();
             var resultSet = statement.executeQuery("select label from tenant_isolation_probe")) {

            assertThat(resultSet.next()).isFalse();
        }
    }

    @Test
    void queryScopedToTenantAOnlyReturnsTenantARows() {
        TenantContext.set(tenantA);

        List<String> labels = transactionTemplate.execute(status -> {
            tenantScopedTransactionAspect.applyTenantContext();
            return jdbcTemplate.queryForList("select label from tenant_isolation_probe", String.class);
        });

        assertThat(labels).containsExactly("A row");
    }

    @Test
    void pooledConnectionReuseDoesNotLeakTenantContextBetweenTransactions() {
        TenantContext.set(tenantA);
        transactionTemplate.executeWithoutResult(status -> tenantScopedTransactionAspect.applyTenantContext());
        TenantContext.clear();

        List<String> labels = jdbcTemplate.queryForList("select label from tenant_isolation_probe", String.class);

        assertThat(labels).isEmpty();
    }

    @Test
    void realTransactionalProxyAppliesTenantContextBeforeQueryExecutes() {
        TenantContext.set(tenantA);

        List<String> labels = probeQueryService.queryLabels();

        assertThat(labels).containsExactly("A row");
    }

    @Test
    void insertWithMismatchedTenantIdIsRejectedByRowLevelSecurity() {
        TenantContext.set(tenantA);

        assertThatThrownBy(() -> transactionTemplate.executeWithoutResult(status -> {
            tenantScopedTransactionAspect.applyTenantContext();
            jdbcTemplate.update(
                "insert into tenant_isolation_probe (id, business_id, label) values (gen_random_uuid(), ?, 'mismatched row')",
                tenantB.value());
        })).isInstanceOf(org.springframework.dao.DataAccessException.class);
    }

    @Test
    void applyTenantContextThrowsWhenNoTenantContextIsSet() {
        TenantContext.clear();

        assertThatThrownBy(() -> tenantScopedTransactionAspect.applyTenantContext())
            .isInstanceOf(MissingTenantContextException.class);
    }
}
