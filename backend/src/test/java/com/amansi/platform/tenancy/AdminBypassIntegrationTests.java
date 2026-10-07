package com.amansi.platform.tenancy;

import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.PostgresIntegrationTest;
import jakarta.persistence.EntityManagerFactory;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class AdminBypassIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    JdbcTemplate jdbcTemplate;

    @Autowired
    @Qualifier("adminJdbcTemplate")
    JdbcTemplate adminJdbcTemplate;

    @Autowired
    EntityManagerFactory entityManagerFactory;

    @Test
    void jpaEntityManagerFactoryIsBoundToTheAppRoleNotTheAdminRole() {
        try (var entityManager = entityManagerFactory.createEntityManager()) {
            var currentUser = (String) entityManager.createNativeQuery("select current_user").getSingleResult();

            assertThat(currentUser).isEqualTo("amansi_app");
        }
    }

    @Test
    void adminRoleSeesRowsAcrossAllTenantsWithoutAnyTenantContextSet() {
        TenantContext.clear();
        var tenantA = TenantId.generate();
        adminJdbcTemplate.update(
            "insert into tenant_isolation_probe (id, business_id, label) values (gen_random_uuid(), ?, 'admin-visible row')",
            tenantA.value());

        List<String> asApp = jdbcTemplate.queryForList("select label from tenant_isolation_probe", String.class);
        List<String> asAdmin = adminJdbcTemplate.queryForList("select label from tenant_isolation_probe", String.class);

        assertThat(asApp).isEmpty();
        assertThat(asAdmin).contains("admin-visible row");

        adminJdbcTemplate.update("delete from tenant_isolation_probe");
    }
}
