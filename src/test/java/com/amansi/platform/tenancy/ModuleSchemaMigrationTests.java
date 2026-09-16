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

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class ModuleSchemaMigrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:18-alpine")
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
            "select schema_name from information_schema.schemata where schema_name = any(?)",
            String.class,
            (Object) new String[]{
                "customeridentity", "driveridentity", "tenancy", "platformadmin", "catalog",
                "cartordering", "paymentscommission", "deliverydispatch", "promotions",
                "reviews", "notifications", "chat", "addressesgeo"
            });

        assertThat(schemas).hasSize(13);
    }
}
