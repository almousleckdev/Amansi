package com.amansi.sharedkernel;

import java.time.Duration;

public interface RateLimiter {
    boolean allowRequest(String key, int maxRequests, Duration window);
}
