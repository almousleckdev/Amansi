package com.amansi.calls.domain;

import java.time.Instant;

public record JoinKey(String url, String token, Instant expiresAt) {

    @Override
    public String toString() {
        return "JoinKey[url=" + url + ", expiresAt=" + expiresAt + "]";
    }
}
