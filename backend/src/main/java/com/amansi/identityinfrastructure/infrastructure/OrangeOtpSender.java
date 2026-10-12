package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.domain.OtpSender;
import com.amansi.platform.api.ProviderUnavailableException;
import com.amansi.sharedkernel.PhoneNumber;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.net.URI;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Map;

class OrangeOtpSender implements OtpSender {

    private static final Logger log = LoggerFactory.getLogger(OrangeOtpSender.class);

    private final RestClient client;
    private final OrangeAccessTokenProvider tokens;
    private final OrangeSmsProperties properties;
    private final OtpSmsMessageComposer composer;

    OrangeOtpSender(
            RestClient client,
            OrangeAccessTokenProvider tokens,
            OrangeSmsProperties properties,
            OtpSmsMessageComposer composer) {
        this.client = client;
        this.tokens = tokens;
        this.properties = properties;
        this.composer = composer;
    }

    @Override
    public void send(PhoneNumber phoneNumber, String code) {
        var request = requestFor(phoneNumber, composer.compose(code));
        try {
            post(request);
        } catch (HttpClientErrorException.Unauthorized unauthorized) {
            tokens.discard();
            retry(request);
        } catch (RestClientException exception) {
            throw failed(exception);
        }
    }

    private void retry(Map<String, Object> request) {
        try {
            post(request);
        } catch (RestClientException exception) {
            throw failed(exception);
        }
    }

    private void post(Map<String, Object> request) {
        client.post()
            .uri(URI.create(properties.smsUrl().replace("{sender}", URLEncoder.encode(properties.senderNumber(), StandardCharsets.UTF_8))))
            .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokens.accessToken())
            .contentType(MediaType.APPLICATION_JSON)
            .body(request)
            .retrieve()
            .toBodilessEntity();
    }

    private Map<String, Object> requestFor(PhoneNumber phoneNumber, String message) {
        return Map.of("outboundSMSMessageRequest", Map.of(
            "address", "tel:" + phoneNumber.value(),
            "senderAddress", properties.senderNumber(),
            "senderName", properties.senderName(),
            "outboundSMSTextMessage", Map.of("message", message)));
    }

    private ProviderUnavailableException failed(RestClientException exception) {
        log.warn("Orange SMS send failed: {}", exception.getClass().getSimpleName());
        return new ProviderUnavailableException("the SMS provider is unavailable");
    }
}
