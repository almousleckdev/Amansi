package com.amansi.driveridentity.application;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
class SupportConfiguration {

    @Bean
    SupportContacts supportContacts(
            @Value("${amansi.support.phone:}") String supportPhone,
            @Value("${amansi.support.emergency-phone:}") String emergencyPhone) {
        return new SupportContacts(blankToNull(supportPhone), blankToNull(emergencyPhone));
    }

    private static String blankToNull(String value) {
        return value.isBlank() ? null : value.trim();
    }
}
