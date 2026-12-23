package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.identityinfrastructure.domain.OtpSender;
import com.amansi.identityinfrastructure.infrastructure.OtpRateLimitProperties;
import com.amansi.platform.api.ExpiredResourceException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Clock;
import java.time.Duration;
import java.time.LocalDate;
import java.util.Map;

@Service
public class OtpService {

    private static final Duration CODE_TTL = Duration.ofMinutes(5);
    private static final Duration RATE_LIMIT_WINDOW = Duration.ofMinutes(10);
    private static final int MAX_REQUESTS_PER_WINDOW = 3;
    private static final int MAX_VERIFY_ATTEMPTS = 5;
    private static final Duration FAILED_VERIFICATION_WINDOW = Duration.ofHours(1);
    private static final int MAX_FAILED_VERIFICATIONS_PER_WINDOW = 5;
    private static final Duration DAILY_CEILING_KEY_TTL = Duration.ofHours(25);

    private final RedisTemplate<String, String> redisTemplate;
    private final OtpSender otpSender;
    private final OtpRateLimitProperties rateLimits;
    private final ApplicationEventPublisher events;
    private final Clock clock;
    private final SecureRandom random = new SecureRandom();

    public OtpService(
            RedisTemplate<String, String> redisTemplate, OtpSender otpSender, OtpRateLimitProperties rateLimits,
            ApplicationEventPublisher events, Clock clock) {
        this.redisTemplate = redisTemplate;
        this.otpSender = otpSender;
        this.rateLimits = rateLimits;
        this.events = events;
        this.clock = clock;
    }

    @Transactional
    public void requestOtp(PhoneNumber phoneNumber, OtpPurpose purpose) {
        requestOtp(phoneNumber, purpose, null);
    }

    @Transactional
    public void requestOtp(PhoneNumber phoneNumber, OtpPurpose purpose, @Nullable String ipAddress) {
        if (ipAddress != null) {
            enforceSlidingWindowLimit(
                "otp-rate:ip:%s".formatted(ipAddress), rateLimits.perIpWindow(), rateLimits.perIpLimit(),
                "too many OTP requests from this network, try again later");
        }
        enforceSlidingWindowLimit(
            "otp-rate:global", rateLimits.globalWindow(), rateLimits.globalLimit(),
            "too many OTP requests right now, try again later");
        enforceDailySendCeiling();

        String rateLimitKey = "otp-rate:%s".formatted(phoneNumber.value());
        Long requestCount = redisTemplate.opsForValue().increment(rateLimitKey);
        if (redisTemplate.getExpire(rateLimitKey) < 0) {
            redisTemplate.expire(rateLimitKey, RATE_LIMIT_WINDOW);
        }
        if (requestCount != null && requestCount > MAX_REQUESTS_PER_WINDOW) {
            throw new RateLimitedException("too many OTP requests for this phone number, try again later");
        }

        String code = "%04d".formatted(random.nextInt(10_000));
        String codeKey = "otp:%s:%s".formatted(purpose, phoneNumber.value());
        redisTemplate.opsForHash().putAll(codeKey, Map.of("code", code, "attempts", "0"));
        redisTemplate.expire(codeKey, CODE_TTL);

        otpSender.send(phoneNumber, code);
    }

    private void enforceSlidingWindowLimit(String key, Duration window, int limit, String message) {
        long nowMillis = clock.millis();
        redisTemplate.opsForZSet().removeRangeByScore(key, 0, nowMillis - window.toMillis());
        redisTemplate.opsForZSet().add(key, nowMillis + ":" + random.nextLong(), nowMillis);
        redisTemplate.expire(key, window);
        Long count = redisTemplate.opsForZSet().zCard(key);
        if (count != null && count > limit) {
            throw new RateLimitedException(message);
        }
    }

    private void enforceDailySendCeiling() {
        String date = LocalDate.now(clock).toString();
        String key = "otp-rate:daily:%s".formatted(date);
        Long sendCount = redisTemplate.opsForValue().increment(key);
        if (redisTemplate.getExpire(key) < 0) {
            redisTemplate.expire(key, DAILY_CEILING_KEY_TTL);
        }
        if (sendCount != null && sendCount == rateLimits.dailySendCeiling()) {
            events.publishEvent(new OtpDailySendCeilingReached(date, sendCount, rateLimits.dailySendCeiling()));
        }
        if (sendCount != null && sendCount > rateLimits.dailySendCeiling()) {
            throw new RateLimitedException("daily OTP send ceiling reached, try again tomorrow");
        }
    }

    public void verifyOtp(PhoneNumber phoneNumber, OtpPurpose purpose, String suppliedCode) {
        String failureKey = "otp-fail:%s:%s".formatted(purpose, phoneNumber.value());
        if (failureCountOf(failureKey) >= MAX_FAILED_VERIFICATIONS_PER_WINDOW) {
            throw new RateLimitedException("too many incorrect codes for this phone number, try again later");
        }

        String codeKey = "otp:%s:%s".formatted(purpose, phoneNumber.value());
        Long attempts = redisTemplate.opsForHash().increment(codeKey, "attempts", 1);
        String storedCode = redisTemplate.<String, String>opsForHash().get(codeKey, "code");

        if (storedCode == null) {
            redisTemplate.delete(codeKey);
            throw new ExpiredResourceException("OTP code expired or was never requested");
        }

        if (attempts != null && attempts > MAX_VERIFY_ATTEMPTS) {
            redisTemplate.delete(codeKey);
            throw new InvalidCredentialsException("incorrect OTP code");
        }

        if (!MessageDigest.isEqual(
                storedCode.getBytes(StandardCharsets.UTF_8), suppliedCode.getBytes(StandardCharsets.UTF_8))) {
            recordFailure(failureKey);
            if (attempts != null && attempts >= MAX_VERIFY_ATTEMPTS) {
                redisTemplate.delete(codeKey);
            }
            throw new InvalidCredentialsException("incorrect OTP code");
        }

        redisTemplate.delete(codeKey);
        redisTemplate.delete(failureKey);
    }

    private long failureCountOf(String failureKey) {
        String value = redisTemplate.opsForValue().get(failureKey);
        return value == null ? 0 : Long.parseLong(value);
    }

    private void recordFailure(String failureKey) {
        redisTemplate.opsForValue().increment(failureKey);
        if (redisTemplate.getExpire(failureKey) < 0) {
            redisTemplate.expire(failureKey, FAILED_VERIFICATION_WINDOW);
        }
    }
}
