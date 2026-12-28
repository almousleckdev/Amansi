package com.amansi.calls.infrastructure;

import java.nio.charset.StandardCharsets;
import java.util.Optional;
import java.util.stream.Stream;

record LiveKitSettings(String url, String apiKey, String apiSecret) {

    private static final int SHORTEST_SECRET_BYTES = 32;

    static Optional<LiveKitSettings> of(String url, String apiKey, String apiSecret) {
        var given = Stream.of(url, apiKey, apiSecret).filter(value -> !value.isBlank()).count();
        if (given == 0) {
            return Optional.empty();
        }
        if (given < 3) {
            throw new IllegalStateException("LiveKit needs its url, its API key and its API secret together");
        }
        if (!url.startsWith("wss://") && !url.startsWith("ws://")) {
            throw new IllegalStateException("the LiveKit url must start with wss://");
        }
        if (apiSecret.strip().getBytes(StandardCharsets.UTF_8).length < SHORTEST_SECRET_BYTES) {
            throw new IllegalStateException("the LiveKit API secret is too short to be a real one");
        }
        return Optional.of(new LiveKitSettings(url.strip(), apiKey.strip(), apiSecret.strip()));
    }

    String httpUrl() {
        return url.replaceFirst("^ws", "http");
    }

    byte[] signingKey() {
        return apiSecret.getBytes(StandardCharsets.UTF_8);
    }

    @Override
    public String toString() {
        return "LiveKitSettings[url=" + url + "]";
    }
}
