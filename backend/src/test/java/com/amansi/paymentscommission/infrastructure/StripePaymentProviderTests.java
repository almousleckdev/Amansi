package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.CancelResult;
import com.amansi.paymentscommission.domain.InvalidWebhookException;
import com.amansi.paymentscommission.domain.PaymentEvent;
import com.amansi.paymentscommission.domain.PaymentEventType;
import com.amansi.paymentscommission.domain.ProviderPayment;
import com.amansi.paymentscommission.domain.ProviderRefund;
import com.amansi.platform.api.ProviderUnavailableException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.HashMap;
import java.util.HexFormat;
import java.util.List;
import java.util.Map;
import java.util.Queue;
import java.util.UUID;
import java.util.concurrent.ConcurrentLinkedQueue;
import java.util.concurrent.CopyOnWriteArrayList;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class StripePaymentProviderTests {

    private static final String SECRET = "sk_test_unit";
    private static final String WEBHOOK_SECRET = "whsec_unit";
    private static final String PAYMENT_INTENT_JSON =
        "{\"id\":\"pi_1\",\"object\":\"payment_intent\",\"client_secret\":\"pi_1_secret_x\","
            + "\"amount\":6890,\"currency\":\"xof\",\"status\":\"%s\"}";
    private static final String UNEXPECTED_STATE_JSON =
        "{\"error\":{\"type\":\"invalid_request_error\",\"code\":\"payment_intent_unexpected_state\","
            + "\"message\":\"cannot cancel\"}}";

    private HttpServer server;
    private final List<RecordedRequest> requests = new CopyOnWriteArrayList<>();
    private final Queue<CannedResponse> responses = new ConcurrentLinkedQueue<>();
    private StripePaymentProvider provider;

    record RecordedRequest(String method, String path, String idempotencyKey, String authorization, String body) {
    }

    record CannedResponse(int status, String body) {
    }

    @BeforeEach
    void startStub() throws IOException {
        server = HttpServer.create(new InetSocketAddress(0), 0);
        server.createContext("/", exchange -> {
            var body = new String(exchange.getRequestBody().readAllBytes(), StandardCharsets.UTF_8);
            requests.add(new RecordedRequest(
                exchange.getRequestMethod(), exchange.getRequestURI().getPath(),
                exchange.getRequestHeaders().getFirst("Idempotency-Key"),
                exchange.getRequestHeaders().getFirst("Authorization"), body));
            var canned = responses.poll();
            var response = canned == null ? new CannedResponse(200, "{}") : canned;
            var bytes = response.body().getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().add("Content-Type", "application/json");
            exchange.sendResponseHeaders(response.status(), bytes.length);
            exchange.getResponseBody().write(bytes);
            exchange.close();
        });
        server.start();
        provider = new StripePaymentProvider(SECRET, WEBHOOK_SECRET, "http://localhost:" + server.getAddress().getPort());
    }

    @AfterEach
    void stopStub() {
        server.stop(0);
    }

    @Test
    void createsAPaymentIntentForTheOrderTotalInWholeXof() {
        var orderId = UUID.randomUUID();
        responses.add(new CannedResponse(200, PAYMENT_INTENT_JSON.formatted("requires_payment_method")));

        var payment = provider.createPayment(Money.of(6890, CurrencyCode.XOF), orderId, "payment-" + orderId);

        assertThat(payment).isEqualTo(new ProviderPayment("pi_1", "pi_1_secret_x"));
        var request = requests.getFirst();
        assertThat(request.method()).isEqualTo("POST");
        assertThat(request.path()).isEqualTo("/v1/payment_intents");
        var form = formOf(request.body());
        assertThat(form).containsEntry("amount", "6890").containsEntry("currency", "xof")
            .containsEntry("metadata[order_id]", orderId.toString())
            .containsEntry("automatic_payment_methods[enabled]", "true");
        assertThat(request.body().split("&")).filteredOn(pair -> pair.startsWith("amount")).hasSize(1);
        assertThat(request.idempotencyKey()).isEqualTo("payment-" + orderId);
        assertThat(request.authorization()).isEqualTo("Bearer " + SECRET);
    }

    @Test
    void readsTheClientSecretOfAnExistingPayment() {
        responses.add(new CannedResponse(200, PAYMENT_INTENT_JSON.formatted("requires_payment_method")));

        var clientSecret = provider.clientSecretOf("pi_1");

        assertThat(clientSecret).isEqualTo("pi_1_secret_x");
        assertThat(requests.getFirst().method()).isEqualTo("GET");
        assertThat(requests.getFirst().path()).isEqualTo("/v1/payment_intents/pi_1");
    }

    @Test
    void refundsInFullWithItsOwnIdempotencyKey() {
        responses.add(new CannedResponse(200,
            "{\"id\":\"re_1\",\"object\":\"refund\",\"status\":\"succeeded\",\"amount\":6890,"
                + "\"currency\":\"xof\",\"payment_intent\":\"pi_1\"}"));
        responses.add(new CannedResponse(200,
            "{\"id\":\"re_2\",\"object\":\"refund\",\"status\":\"pending\",\"amount\":6890,"
                + "\"currency\":\"xof\",\"payment_intent\":\"pi_1\"}"));

        var succeeded = provider.refund("pi_1", Money.of(6890, CurrencyCode.XOF), "refund-x");
        var pending = provider.refund("pi_1", Money.of(6890, CurrencyCode.XOF), "refund-y");

        assertThat(succeeded).isEqualTo(new ProviderRefund("re_1", true));
        assertThat(pending).isEqualTo(new ProviderRefund("re_2", false));
        var request = requests.getFirst();
        assertThat(request.method()).isEqualTo("POST");
        assertThat(request.path()).isEqualTo("/v1/refunds");
        var form = formOf(request.body());
        assertThat(form).containsEntry("payment_intent", "pi_1").containsEntry("amount", "6890");
        assertThat(request.body().split("&")).filteredOn(pair -> pair.startsWith("amount")).hasSize(1);
        assertThat(request.idempotencyKey()).isEqualTo("refund-x");
    }

    @Test
    void cancelReturnsCancelled() {
        responses.add(new CannedResponse(200, PAYMENT_INTENT_JSON.formatted("requires_payment_method")));
        responses.add(new CannedResponse(200, PAYMENT_INTENT_JSON.formatted("canceled")));

        var result = provider.cancelPayment("pi_1");

        assertThat(result).isEqualTo(CancelResult.CANCELLED);
        assertThat(requests.get(1).method()).isEqualTo("POST");
        assertThat(requests.get(1).path()).isEqualTo("/v1/payment_intents/pi_1/cancel");
    }

    @Test
    void cancelReturnsAlreadySucceededWhenThePaymentWasCaptured() {
        responses.add(new CannedResponse(200, PAYMENT_INTENT_JSON.formatted("requires_payment_method")));
        responses.add(new CannedResponse(400, UNEXPECTED_STATE_JSON));
        responses.add(new CannedResponse(200, PAYMENT_INTENT_JSON.formatted("succeeded")));

        var result = provider.cancelPayment("pi_1");

        assertThat(result).isEqualTo(CancelResult.ALREADY_SUCCEEDED);
        assertThat(requests).hasSize(3);
    }

    @Test
    void cancelReturnsCancelledWhenThePaymentWasAlreadyCancelled() {
        responses.add(new CannedResponse(200, PAYMENT_INTENT_JSON.formatted("requires_payment_method")));
        responses.add(new CannedResponse(400, UNEXPECTED_STATE_JSON));
        responses.add(new CannedResponse(200, PAYMENT_INTENT_JSON.formatted("canceled")));

        assertThat(provider.cancelPayment("pi_1")).isEqualTo(CancelResult.CANCELLED);
    }

    @Test
    void cancelIsUnavailableWhenThePaymentIsInAnotherState() {
        responses.add(new CannedResponse(200, PAYMENT_INTENT_JSON.formatted("requires_payment_method")));
        responses.add(new CannedResponse(400, UNEXPECTED_STATE_JSON));
        responses.add(new CannedResponse(200, PAYMENT_INTENT_JSON.formatted("processing")));

        assertThatThrownBy(() -> provider.cancelPayment("pi_1"))
            .isInstanceOf(ProviderUnavailableException.class)
            .hasMessage("payment provider is unavailable");
    }

    @Test
    void aProviderErrorBecomesProviderUnavailableWithAFixedMessage() {
        var failure = new CannedResponse(500, "{\"error\":{\"message\":\"boom sk_test_unit\"}}");
        responses.addAll(List.of(failure, failure, failure, failure));
        var orderId = UUID.randomUUID();

        assertThatThrownBy(() -> provider.createPayment(Money.of(6890, CurrencyCode.XOF), orderId, "payment-" + orderId))
            .isInstanceOf(ProviderUnavailableException.class)
            .hasMessage("payment provider is unavailable")
            .satisfies(e -> assertThat(e.getMessage()).doesNotContain(SECRET).doesNotContain("boom"));
    }

    @Test
    void aBlankApiKeyFailsTheCallNotTheStartup() {
        var unconfigured = new StripePaymentProvider("", "", null);

        assertThatThrownBy(() -> unconfigured.clientSecretOf("pi_1"))
            .isInstanceOf(ProviderUnavailableException.class)
            .hasMessage("payment provider is unavailable");
    }

    @Test
    void verifiesAWebhookSignatureAndMapsPaymentEvents() {
        var succeeded = paymentEventPayload("evt_1", "payment_intent.succeeded");
        var failed = paymentEventPayload("evt_2", "payment_intent.payment_failed");
        var cancelled = paymentEventPayload("evt_3", "payment_intent.canceled");

        assertThat(parse(succeeded)).isEqualTo(
            new PaymentEvent("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, "pi_1", 6890, "xof", null));
        assertThat(parse(failed).type()).isEqualTo(PaymentEventType.PAYMENT_FAILED);
        assertThat(parse(cancelled).type()).isEqualTo(PaymentEventType.PAYMENT_CANCELLED);
    }

    @Test
    void theSucceededAmountIsTheAmountReceived() {
        var payload = "{\"id\":\"evt_9\",\"object\":\"event\",\"type\":\"payment_intent.succeeded\","
            + "\"api_version\":\"2024-06-20\",\"data\":{\"object\":{\"id\":\"pi_1\",\"object\":\"payment_intent\","
            + "\"amount\":6890,\"amount_received\":6000,\"currency\":\"xof\"}}}";

        assertThat(parse(payload).amountMinorUnits()).isEqualTo(6000);
    }

    @Test
    void aVerifiedEventWithAnUnexpectedShapeIsUnavailableNotAnInvalidSignature() {
        var payload = "{\"id\":\"evt_10\",\"object\":\"event\",\"type\":\"payment_intent.succeeded\","
            + "\"api_version\":\"2024-06-20\",\"data\":{\"object\":{\"id\":\"re_secret_1\",\"object\":\"refund\","
            + "\"amount\":6890,\"currency\":\"xof\",\"payment_intent\":\"pi_1\"}}}";

        assertThatThrownBy(() -> parse(payload))
            .isInstanceOf(ProviderUnavailableException.class)
            .hasMessage("payment provider is unavailable")
            .hasNoCause()
            .satisfies(e -> assertThat(e.getMessage()).doesNotContain("re_secret_1").doesNotContain(WEBHOOK_SECRET));
    }

    @Test
    void mapsRefundEventsUsingThePaymentIntentAsTheReference() {
        assertThat(parse(refundEventPayload("evt_4", "refund.updated", "succeeded"))).isEqualTo(
            new PaymentEvent("evt_4", PaymentEventType.REFUND_SUCCEEDED, "pi_1", 6890, "xof", "re_1"));
        assertThat(parse(refundEventPayload("evt_5", "refund.updated", "failed")).type())
            .isEqualTo(PaymentEventType.REFUND_FAILED);
        assertThat(parse(refundEventPayload("evt_6", "refund.updated", "canceled")).type())
            .isEqualTo(PaymentEventType.REFUND_FAILED);
        assertThat(parse(refundEventPayload("evt_7", "refund.failed", "failed")).type())
            .isEqualTo(PaymentEventType.REFUND_FAILED);
    }

    @Test
    void ignoresUnhandledEventTypesWithAnEmptyReference() {
        var payload = "{\"id\":\"evt_8\",\"object\":\"event\",\"type\":\"customer.created\","
            + "\"api_version\":\"2024-06-20\",\"data\":{\"object\":{\"id\":\"cus_1\",\"object\":\"customer\"}}}";

        var event = parse(payload);

        assertThat(event.type()).isEqualTo(PaymentEventType.IGNORED);
        assertThat(event.paymentReference()).isEmpty();
    }

    @Test
    void rejectsAMissingWrongOrStaleSignature() {
        var payload = paymentEventPayload("evt_1", "payment_intent.succeeded");
        var now = Instant.now().getEpochSecond();
        var wrongSecret = signatureHeader(payload, "whsec_other", now);
        var stale = signatureHeader(payload, WEBHOOK_SECRET, now - 600);

        assertInvalid(payload, null);
        assertInvalid(payload, " ");
        assertInvalid(payload, wrongSecret);
        assertInvalid(payload, stale);
    }

    @Test
    void rejectsAMalformedPayload() {
        var payload = "not json";

        assertInvalid(payload, signatureHeader(payload, WEBHOOK_SECRET, Instant.now().getEpochSecond()));
    }

    private Map<String, String> formOf(String body) {
        var form = new HashMap<String, String>();
        for (var pair : body.split("&")) {
            var parts = pair.split("=", 2);
            form.put(URLDecoder.decode(parts[0], StandardCharsets.UTF_8), URLDecoder.decode(parts[1], StandardCharsets.UTF_8));
        }
        return form;
    }

    private void assertInvalid(String payload, String header) {
        assertThatThrownBy(() -> provider.parseWebhook(payload.getBytes(StandardCharsets.UTF_8), header))
            .isInstanceOf(InvalidWebhookException.class)
            .hasMessage("invalid webhook signature");
    }

    private PaymentEvent parse(String payload) {
        var header = signatureHeader(payload, WEBHOOK_SECRET, Instant.now().getEpochSecond());
        return provider.parseWebhook(payload.getBytes(StandardCharsets.UTF_8), header);
    }

    private String paymentEventPayload(String eventId, String type) {
        return "{\"id\":\"%s\",\"object\":\"event\",\"type\":\"%s\",\"api_version\":\"2024-06-20\","
            .formatted(eventId, type)
            + "\"data\":{\"object\":{\"id\":\"pi_1\",\"object\":\"payment_intent\",\"amount\":6890,"
            + "\"currency\":\"xof\"}}}";
    }

    private String refundEventPayload(String eventId, String type, String status) {
        return "{\"id\":\"%s\",\"object\":\"event\",\"type\":\"%s\",\"api_version\":\"2024-06-20\","
            .formatted(eventId, type)
            + "\"data\":{\"object\":{\"id\":\"re_1\",\"object\":\"refund\",\"status\":\"%s\","
                .formatted(status)
            + "\"amount\":6890,\"currency\":\"xof\",\"payment_intent\":\"pi_1\"}}}";
    }

    private String signatureHeader(String payload, String secret, long timestamp) {
        try {
            var mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            var signature = mac.doFinal((timestamp + "." + payload).getBytes(StandardCharsets.UTF_8));
            return "t=" + timestamp + ",v1=" + HexFormat.of().formatHex(signature);
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }
}
