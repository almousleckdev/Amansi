package com.amansi.platform.tenancy;

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.datasource.DataSourceTransactionManager;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

import javax.sql.DataSource;

@Configuration
public class AdminTransactionConfig {

    @Bean(defaultCandidate = false)
    @Qualifier("adminTransactionManager")
    public PlatformTransactionManager adminTransactionManager(@Qualifier("adminDataSource") DataSource adminDataSource) {
        return new DataSourceTransactionManager(adminDataSource);
    }

    @Bean(defaultCandidate = false)
    @Qualifier("adminTransactionTemplate")
    public TransactionTemplate adminTransactionTemplate(
            @Qualifier("adminTransactionManager") PlatformTransactionManager adminTransactionManager) {
        return new TransactionTemplate(adminTransactionManager);
    }
}
