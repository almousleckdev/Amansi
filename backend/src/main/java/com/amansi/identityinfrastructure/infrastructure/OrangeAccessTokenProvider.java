package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.platform.api.ProviderUnavailableException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import tools.jackson.databind.JsonNode;

import java.net.URI;
import java.time.Clock;
import java.time.Duration;

class OrangeAccessTokenProvider {

    private static final Logger log = LoggerFactory.getLogger(OrangeAccessTokenProvider.class);
    private static final Duration RENEWAL_MARGIN = Duration.ofSeconds(60);

    private final RestClient client;
    private final OrangeSmsProperties properties;
    private final Clock clock;
    private OrangeAccessToken current;

    OrangeAccessTokenProvider(RestClient client, OrangeSmsProperties properties, Clock clock) {
        this.client = client;
        this.properties = properties;
        this.clock = clock;
    }

    synchronized String accessToken() {
        if (current == null || !current.isUsableAt(clock.instant())) {
            current = requestToken();
        }
        return current.value();
    }

    synchronized void discard() {
        current = null;
    }

    private OrangeAccessToken requestToken() {
        var form = new LinkedMultiValueMap<String, String>();
        form.add("grant_type", "client_credentials");
        try {
            var body = client.post()
                .uri(URI.create(properties.tokenUrl()))
                .header(HttpHeaders.AUTHORIZATION, properties.authorizationHeader())
                .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                .body(form)
                .retrieve()
                .body(JsonNode.class);
            return tokenOf(body);
        } catch (RestClientException exception) {
            log.warn("Orange token request failed: {}", exception.getClass().getSimpleName());
            throw new ProviderUnavailableException("the SMS provider is unavailable");
        }
    }

    private OrangeAccessToken tokenOf(JsonNode body) {
        var value = body == null ? "" : body.path("access_token").asString();
        if (value.isBlank()) {
            log.warn("Orange token response had no access token");
            throw new ProviderUnavailableException("the SMS provider is unavailable");
        }
        var lifetime = Duration.ofSeconds(body.path("expires_in").asLong(0));
        return new OrangeAccessToken(value, clock.instant().plus(lifetime).minus(RENEWAL_MARGIN));
    }
}
