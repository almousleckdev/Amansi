package com.amansi.calls.infrastructure;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.DefaultValue;

import java.util.Optional;

@ConfigurationProperties(prefix = "amansi.livekit")
record LiveKitProperties(
    @DefaultValue("") String url, @DefaultValue("") String apiKey, @DefaultValue("") String apiSecret) {

    Optional<LiveKitSettings> settings() {
        return LiveKitSettings.of(url, apiKey, apiSecret);
    }

    @Override
    public String toString() {
        return "LiveKitProperties[url=" + url + "]";
    }
}
