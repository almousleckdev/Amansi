package com.amansi.reviews.infrastructure;

import com.amansi.reviews.application.DevelopmentReviewSeeder;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

@Component
@Profile("!prod")
@ConditionalOnProperty(name = "amansi.dev-seed.reviews", havingValue = "true")
class DevelopmentReviewSeedRunner implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(DevelopmentReviewSeedRunner.class);

    private final DevelopmentReviewSeeder seeder;

    DevelopmentReviewSeedRunner(DevelopmentReviewSeeder seeder) {
        this.seeder = seeder;
    }

    @Override
    public void run(ApplicationArguments args) {
        var seeded = seeder.seedMissing();
        log.info("seeded sample reviews for {} restaurant location(s) without reviews", seeded);
    }
}
