package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.identityinfrastructure.domain.OtpSender;
import com.amansi.platform.api.ExpiredResourceException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Duration;
import java.util.Map;

@Service
public class OtpService {

    private static final Duration CODE_TTL = Duration.ofMinutes(5);
    private static final Duration RATE_LIMIT_WINDOW = Duration.ofMinutes(10);
    private static final int MAX_REQUESTS_PER_WINDOW = 3;
    private static final int MAX_VERIFY_ATTEMPTS = 5;
    private static final Duration FAILED_VERIFICATION_WINDOW = Duration.ofHours(1);
    private static final int MAX_FAILED_VERIFICATIONS_PER_WINDOW = 5;

    private final RedisTemplate<String, String> redisTemplate;
    private final OtpSender otpSender;
    private final SecureRandom random = new SecureRandom();

    public OtpService(RedisTemplate<String, String> redisTemplate, OtpSender otpSender) {
        this.redisTemplate = redisTemplate;
        this.otpSender = otpSender;
    }

    public void requestOtp(PhoneNumber phoneNumber, OtpPurpose purpose) {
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
