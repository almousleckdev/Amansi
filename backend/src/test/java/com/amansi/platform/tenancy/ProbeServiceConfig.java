package com.amansi.platform.tenancy;

import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.jdbc.core.JdbcTemplate;

@TestConfiguration
class ProbeServiceConfig {

    @Bean
    ProbeQueryService probeQueryService(JdbcTemplate jdbcTemplate) {
        return new ProbeQueryService(jdbcTemplate);
    }
}
