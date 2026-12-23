package com.amansi.catalog.infrastructure;

import com.amansi.catalog.application.DevelopmentCatalogSeeder;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

@Component
@Profile("!prod")
@ConditionalOnProperty(name = "amansi.dev-seed.restaurants", havingValue = "true")
class DevelopmentCatalogSeedRunner implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(DevelopmentCatalogSeedRunner.class);

    private final DevelopmentCatalogSeeder seeder;

    DevelopmentCatalogSeedRunner(DevelopmentCatalogSeeder seeder) {
        this.seeder = seeder;
    }

    @Override
    public void run(ApplicationArguments args) {
        var seeded = seeder.seedMissing();
        log.info("seeded {} sample restaurant(s) with menus", seeded);
    }
}
