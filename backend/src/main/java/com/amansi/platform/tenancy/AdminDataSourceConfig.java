package com.amansi.platform.tenancy;

import com.zaxxer.hikari.HikariDataSource;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.jdbc.autoconfigure.DataSourceProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.JdbcTemplate;

import javax.sql.DataSource;

@Configuration
public class AdminDataSourceConfig {

    private static final long KEEPALIVE_MILLIS = 30_000;

    @Bean(defaultCandidate = false)
    public DataSource adminDataSource(
            DataSourceProperties properties,
            @Value("${amansi.admin-datasource.username}") String username,
            @Value("${amansi.admin-datasource.password}") String password) {
        var dataSource = new HikariDataSource();
        dataSource.setJdbcUrl(properties.getUrl());
        dataSource.setUsername(username);
        dataSource.setPassword(password);
        dataSource.setPoolName("amansi-admin-pool");
        dataSource.setMaximumPoolSize(2);
        dataSource.setKeepaliveTime(KEEPALIVE_MILLIS);
        return dataSource;
    }

    @Bean(defaultCandidate = false)
    @Qualifier("adminJdbcTemplate")
    public JdbcTemplate adminJdbcTemplate(@Qualifier("adminDataSource") DataSource adminDataSource) {
        return new JdbcTemplate(adminDataSource);
    }
}
