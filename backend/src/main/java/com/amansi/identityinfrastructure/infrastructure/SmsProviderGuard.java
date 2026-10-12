package com.amansi.identityinfrastructure.infrastructure;

import jakarta.annotation.PostConstruct;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.util.Set;

@Component
class SmsProviderGuard {

    private static final Set<String> KNOWN_PROVIDERS = Set.of("log", "orange");

    private final String provider;

    SmsProviderGuard(@Value("${amansi.sms.provider:log}") String provider) {
        this.provider = provider;
    }

    @PostConstruct
    void rejectUnknownProvider() {
        if (!KNOWN_PROVIDERS.contains(provider)) {
            throw new IllegalStateException("amansi.sms.provider must be one of " + KNOWN_PROVIDERS + " but was " + provider);
        }
    }
}
