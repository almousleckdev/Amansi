package com.amansi.testsupport;

import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;

@TestConfiguration
public class StuckEmailSenderConfiguration {

    @Bean
    @Primary
    StuckEmailSender stuckEmailSender() {
        return new StuckEmailSender();
    }
}
