package com.amansi.platform.tenancy;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

class ProbeQueryService {

    private final JdbcTemplate jdbcTemplate;

    ProbeQueryService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @Transactional
    @TenantScoped
    public List<String> queryLabels() {
        return jdbcTemplate.queryForList("select label from tenant_isolation_probe", String.class);
    }
}
