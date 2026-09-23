package com.amansi.platform.tenancy;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class ModuleSchemaMigrationTests {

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
    }

    @Autowired
    JdbcTemplate jdbcTemplate;

    @Test
    void everyDataOwningModuleHasItsOwnSchema() {
        List<String> schemas = jdbcTemplate.queryForList(
            "select nspname from pg_catalog.pg_namespace where nspname = any(?)",
            String.class,
            (Object) new String[]{
                "customeridentity", "driveridentity", "vendormanagement", "platformadmin", "catalog",
                "cartordering", "paymentscommission", "deliverydispatch", "promotions",
                "reviews", "notifications", "chat", "addressesgeo", "wishlist"
            });

        assertThat(schemas).containsExactlyInAnyOrder(
            "customeridentity", "driveridentity", "vendormanagement", "platformadmin", "catalog",
            "cartordering", "paymentscommission", "deliverydispatch", "promotions",
            "reviews", "notifications", "chat", "addressesgeo", "wishlist");
    }

    @Test
    void appRoleCanOnlyReachTheCategoryTableWithinThePlatformAdminSchema() {
        List<String> adminOnlyTables = List.of("admin_user", "role", "role_permission", "admin_user_role", "audit_log");

        for (String table : adminOnlyTables) {
            Boolean canSelect = jdbcTemplate.queryForObject(
                "select has_table_privilege('amansi_app', ?, 'select')", Boolean.class,
                "platformadmin." + table);
            assertThat(canSelect).as("amansi_app should not read platformadmin.%s", table).isFalse();
        }

        Boolean canSelectCategory = jdbcTemplate.queryForObject(
            "select has_table_privilege('amansi_app', 'platformadmin.category', 'select')", Boolean.class);
        assertThat(canSelectCategory).as("amansi_app must read the public category table").isTrue();
    }
}
