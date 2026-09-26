package com.amansi.platform.tenancy;

import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.transaction.support.TransactionTemplate;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class AdminTransactionIntegrationTests {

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
    }

    @Autowired
    @Qualifier("adminJdbcTemplate")
    JdbcTemplate adminJdbc;

    @Autowired
    @Qualifier("adminTransactionTemplate")
    TransactionTemplate adminTransaction;

    private static JdbcTemplate superuserJdbc() {
        return new JdbcTemplate(new DriverManagerDataSource(postgres.getJdbcUrl(), "postgres", "postgres"));
    }

    @BeforeEach
    void createProbeTable() {
        var superuser = superuserJdbc();
        superuser.execute("create table if not exists public.admin_tx_probe (id int primary key)");
        superuser.execute("grant select, insert, update, delete on public.admin_tx_probe to amansi_admin");
    }

    @AfterAll
    static void dropProbeTable() {
        superuserJdbc().execute("drop table if exists public.admin_tx_probe");
    }

    private String transactionId() {
        return adminJdbc.queryForObject("select pg_current_xact_id()::text", String.class);
    }

    @Test
    void statementsInsideTheTemplateShareOneTransaction() {
        var ids = adminTransaction.execute(status -> new String[] {transactionId(), transactionId()});

        assertThat(ids[0]).isEqualTo(ids[1]);
    }

    @Test
    void statementsOutsideAnyTransactionDoNotShareOne() {
        assertThat(transactionId()).isNotEqualTo(transactionId());
    }

    @Test
    void aFailureInsideTheTemplateRollsTheTransactionBack() {
        adminJdbc.execute("delete from public.admin_tx_probe");
        try {
            adminTransaction.executeWithoutResult(status -> {
                adminJdbc.update("insert into public.admin_tx_probe (id) values (1)");
                throw new IllegalStateException("boom");
            });
        } catch (IllegalStateException expected) {
        }

        assertThat(adminJdbc.queryForObject("select count(*) from public.admin_tx_probe", Long.class)).isZero();
    }
}
