package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.ApplePushEnvironment;
import com.amansi.notifications.domain.PushOutcome;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.ObjectMapper;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.Set;

class ApplePushConnection {

    private static final Logger LOG = LoggerFactory.getLogger(ApplePushConnection.class);
    private static final Set<String> DEAD_PHONE = Set.of("BadDeviceToken", "Unregistered", "ExpiredToken");
    private static final String EXPIRED_KEY_TOKEN = "ExpiredProviderToken";
    private static final int ATTEMPTS = 2;

    private final ApplePushProperties properties;
    private final ApplePushTokens tokens;
    private final ObjectMapper json;
    private final Duration timeout;
    private final HttpClient client;

    ApplePushConnection(ApplePushProperties properties, ApplePushTokens tokens, ObjectMapper json, Duration timeout) {
        this.properties = properties;
        this.tokens = tokens;
        this.json = json;
        this.timeout = timeout;
        this.client = HttpClient.newBuilder().version(HttpClient.Version.HTTP_2).connectTimeout(timeout).build();
    }

    PushOutcome deliver(ApplePush push) {
        var problem = "";
        for (var attempt = 0; attempt < ATTEMPTS; attempt++) {
            var keyToken = tokens.current();
            try {
                var answer = client.send(request(push, keyToken), HttpResponse.BodyHandlers.ofString());
                if (answer.statusCode() == 200) {
                    return PushOutcome.DELIVERED;
                }
                var reason = reasonOf(answer.body());
                problem = answer.statusCode() + " " + reason;
                if (DEAD_PHONE.contains(reason)) {
                    LOG.info("apple no longer knows the phone of {}: {}", push.subject(), problem);
                    return PushOutcome.TOKEN_INVALID;
                }
                if (EXPIRED_KEY_TOKEN.equals(reason)) {
                    tokens.forget(keyToken);
                } else if (answer.statusCode() < 500) {
                    break;
                }
            } catch (IOException failure) {
                problem = failure.getClass().getSimpleName();
            } catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
                return PushOutcome.FAILED;
            }
        }
        LOG.warn("apple did not accept the push of {}: {}", push.subject(), problem);
        return PushOutcome.FAILED;
    }

    private HttpRequest request(ApplePush push, String keyToken) {
        var server = push.environment() == ApplePushEnvironment.SANDBOX
            ? properties.sandboxUrl() : properties.productionUrl();
        return HttpRequest.newBuilder(URI.create(server + "/3/device/" + push.token()))
            .timeout(timeout)
            .header("authorization", "bearer " + keyToken)
            .header("apns-push-type", push.type())
            .header("apns-topic", push.topic())
            .header("apns-priority", "10")
            .header("apns-expiration", Long.toString(push.expiresAt().getEpochSecond()))
            .POST(HttpRequest.BodyPublishers.ofString(json.writeValueAsString(push.body())))
            .build();
    }

    private String reasonOf(String body) {
        try {
            return json.readTree(body).path("reason").asString("");
        } catch (JacksonException unreadable) {
            return "";
        }
    }
}
