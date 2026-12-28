package com.amansi.calls.interfaces;

import java.time.Instant;

public record JoinKeyResponse(String url, String token, Instant expiresAt) {

    @Override
    public String toString() {
        return "JoinKeyResponse[url=" + url + ", expiresAt=" + expiresAt + "]";
    }
}
