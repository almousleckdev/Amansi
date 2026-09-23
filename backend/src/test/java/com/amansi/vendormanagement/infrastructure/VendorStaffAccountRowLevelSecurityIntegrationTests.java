package com.amansi.vendormanagement.infrastructure;

import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScopedTransactionAspect;
import com.amansi.sharedkernel.TenantId;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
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
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class VendorStaffAccountRowLevelSecurityIntegrationTests {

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

    @Autowired
    JdbcTemplate jdbcTemplate;

    @Autowired
    @Qualifier("adminJdbcTemplate")
    JdbcTemplate adminJdbcTemplate;

    @Autowired
    PlatformTransactionManager transactionManager;

    @Autowired
    TenantScopedTransactionAspect tenantScopedTransactionAspect;

    private static final String PHONE = "+22370000099";

    @AfterEach
    void cleanUp() {
        TenantContext.clear();
        adminJdbcTemplate.update("delete from vendormanagement.vendor_staff_account where phone_number = ?", PHONE);
    }

    @Test
    void anUnlinkedVendorStaffAccountIsInvisibleToARealTenantContextViaTheAppRole() {
        adminJdbcTemplate.update(
            """
            insert into vendormanagement.vendor_staff_account
                (id, business_id, phone_number, role, location_scope_type, created_at)
            values (?, null, ?, 'OWNER', 'ALL', now())
            """,
            UUID.randomUUID(), PHONE);

        var transactionTemplate = new TransactionTemplate(transactionManager);
        var someTenant = TenantId.generate();

        TenantContext.set(someTenant);
        List<String> visibleRows = transactionTemplate.execute(status -> {
            tenantScopedTransactionAspect.applyTenantContext();
            return jdbcTemplate.queryForList(
                "select phone_number from vendormanagement.vendor_staff_account where phone_number = ?",
                String.class, PHONE);
        });
        TenantContext.clear();

        assertThat(visibleRows).isEmpty();
    }
}
