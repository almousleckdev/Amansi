package com.amansi.identityinfrastructure.application;

import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.RateLimiter;
import org.jspecify.annotations.Nullable;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.util.UUID;

@Component
public class PasswordReconfirmation {

    public static final String FAILURE_CODE = "PASSWORD_CONFIRMATION_FAILED";

    private static final Duration RATE_LIMIT_WINDOW = Duration.ofMinutes(10);
    private static final int MAX_ATTEMPTS_PER_WINDOW = 5;

    private final PasswordEncoder passwordEncoder;
    private final RateLimiter rateLimiter;

    public PasswordReconfirmation(PasswordEncoder passwordEncoder, RateLimiter rateLimiter) {
        this.passwordEncoder = passwordEncoder;
        this.rateLimiter = rateLimiter;
    }

    public void require(UUID accountId, @Nullable String storedHash, @Nullable String rawPassword) {
        if (storedHash == null) {
            return;
        }
        var rateLimitKey = "password-reconfirmation-rate:%s".formatted(accountId);
        if (!rateLimiter.allowRequest(rateLimitKey, MAX_ATTEMPTS_PER_WINDOW, RATE_LIMIT_WINDOW)) {
            throw new RateLimitedException("too many password attempts, try again later");
        }
        if (rawPassword == null || rawPassword.isBlank() || !passwordEncoder.matches(rawPassword, storedHash)) {
            throw new DomainException("the password is incorrect", FAILURE_CODE);
        }
    }
}
