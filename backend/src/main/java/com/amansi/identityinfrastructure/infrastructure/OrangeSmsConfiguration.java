package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.domain.OtpSender;
import jakarta.validation.Validation;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.boot.context.properties.bind.Binder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.env.Environment;

import java.time.Clock;
import java.time.Duration;

@Configuration
@ConditionalOnProperty(name = "amansi.sms.provider", havingValue = "orange")
class OrangeSmsConfiguration {

    private static final Duration TIMEOUT = Duration.ofSeconds(8);

    @Bean
    OrangeSmsProperties orangeSmsProperties(Environment environment) {
        var properties = Binder.get(environment)
            .bind("amansi.sms.orange", OrangeSmsProperties.class)
            .orElseThrow(() -> new IllegalStateException("amansi.sms.orange.* is required when amansi.sms.provider is orange"));
        var violations = Validation.buildDefaultValidatorFactory().getValidator().validate(properties);
        if (!violations.isEmpty()) {
            var fields = violations.stream().map(violation -> violation.getPropertyPath().toString()).sorted().toList();
            throw new IllegalStateException("invalid amansi.sms.orange configuration for: " + fields);
        }
        return properties;
    }

    @Bean
    OtpSender orangeOtpSender(OrangeSmsProperties properties, Clock clock) {
        var client = OrangeSmsRestClientFactory.create(TIMEOUT);
        return new OrangeOtpSender(
            client, new OrangeAccessTokenProvider(client, properties, clock), properties, new OtpSmsMessageComposer());
    }

}
