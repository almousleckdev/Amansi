package com.amansi.testsupport;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import javax.sql.DataSource;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

public final class SeedDataSource {

    private static final int MAX_CONNECTIONS = 4;
    private static final Map<String, DataSource> POOLS = new ConcurrentHashMap<>();

    private SeedDataSource() {
    }

    public static DataSource of(String jdbcUrl) {
        return POOLS.computeIfAbsent(jdbcUrl, SeedDataSource::open);
    }

    private static DataSource open(String jdbcUrl) {
        var config = new HikariConfig();
        config.setJdbcUrl(jdbcUrl);
        config.setUsername("postgres");
        config.setPassword("postgres");
        config.setMaximumPoolSize(MAX_CONNECTIONS);
        config.setMinimumIdle(1);
        config.setPoolName("test-seed");
        return new HikariDataSource(config);
    }
}
