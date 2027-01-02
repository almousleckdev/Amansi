package com.amansi.testsupport;

import com.amansi.paymentscommission.domain.ProviderPaymentStateStatus;
import com.amansi.paymentscommission.domain.CancelResult;
import com.amansi.paymentscommission.domain.InvalidWebhookException;
import com.amansi.paymentscommission.domain.PaymentEvent;
import com.amansi.paymentscommission.domain.PaymentEventType;
import com.amansi.paymentscommission.domain.PaymentProvider;
import com.amansi.paymentscommission.domain.ProviderPayment;
import com.amansi.paymentscommission.domain.ProviderPaymentState;
import com.amansi.paymentscommission.domain.ProviderRefund;
import com.amansi.platform.api.ProviderUnavailableException;
import com.amansi.sharedkernel.Money;

import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.function.Consumer;

public class FakePaymentProvider implements PaymentProvider {

    public static final String VALID_SIGNATURE = "valid";

    private final Map<String, ProviderPayment> paymentsByKey = new ConcurrentHashMap<>();
    private final Map<String, ProviderRefund> refundsByKey = new ConcurrentHashMap<>();
    private final List<String> refundKeys = new CopyOnWriteArrayList<>();
    private final List<String> attemptedRefundKeys = new CopyOnWriteArrayList<>();
    private final List<String> cancelledReferences = new CopyOnWriteArrayList<>();
    private final Map<String, ProviderPaymentState> statesByReference = new ConcurrentHashMap<>();
    private final AtomicInteger createCalls = new AtomicInteger();
    private final AtomicInteger retrieveCalls = new AtomicInteger();
    private final Set<String> failingRetrievals = ConcurrentHashMap.newKeySet();
    private volatile CancelResult nextCancelResult = CancelResult.CANCELLED;
    private volatile boolean refundsSucceedImmediately = true;
    private volatile boolean failRefunds;
    private volatile boolean failCreates;
    private volatile boolean failCancels;
    private final Set<String> failingRefundKeys = ConcurrentHashMap.newKeySet();
    private final Set<String> crashingRefundKeys = ConcurrentHashMap.newKeySet();
    private final Set<String> crashingCancelReferences = ConcurrentHashMap.newKeySet();
    private final Set<String> inFlightRefundKeys = ConcurrentHashMap.newKeySet();
    private volatile Consumer<ProviderRefund> onRefundCreated = refund -> { };

    public void reset() {
        paymentsByKey.clear();
        refundsByKey.clear();
        refundKeys.clear();
        attemptedRefundKeys.clear();
        cancelledReferences.clear();
        createCalls.set(0);
        retrieveCalls.set(0);
        statesByReference.clear();
        failingRetrievals.clear();
        nextCancelResult = CancelResult.CANCELLED;
        refundsSucceedImmediately = true;
        failRefunds = false;
        failCreates = false;
        failCancels = false;
        failingRefundKeys.clear();
        crashingRefundKeys.clear();
        crashingCancelReferences.clear();
        inFlightRefundKeys.clear();
        onRefundCreated = refund -> { };
    }

    public void onRefundCreated(Consumer<ProviderRefund> hook) {
        this.onRefundCreated = hook;
    }

    public String refundReferenceFor(String idempotencyKey) {
        return refundsByKey.get(idempotencyKey).reference();
    }

    public void crashRefundsFor(String idempotencyKey) {
        crashingRefundKeys.add(idempotencyKey);
    }

    public void crashCancelsFor(String providerReference) {
        crashingCancelReferences.add(providerReference);
    }

    public void failRefundsFor(String idempotencyKey) {
        failingRefundKeys.add(idempotencyKey);
    }

    public void cancelResult(CancelResult result) {
        this.nextCancelResult = result;
    }

    public void refundsSucceedImmediately(boolean value) {
        this.refundsSucceedImmediately = value;
    }

    public void failRefunds(boolean value) {
        this.failRefunds = value;
    }

    public void failCreates(boolean value) {
        this.failCreates = value;
    }

    public void failCancels(boolean value) {
        this.failCancels = value;
    }

    public void providerSays(String reference, ProviderPaymentState state) {
        statesByReference.put(reference, state);
    }

    public void failRetrievalsFor(String reference) {
        failingRetrievals.add(reference);
    }

    public int retrieveCalls() {
        return retrieveCalls.get();
    }

    public int createCalls() {
        return createCalls.get();
    }

    public List<String> refundKeys() {
        return List.copyOf(refundKeys);
    }

    public List<String> attemptedRefundKeys() {
        return List.copyOf(attemptedRefundKeys);
    }

    public List<String> cancelledReferences() {
        return List.copyOf(cancelledReferences);
    }

    @Override
    public ProviderPayment createPayment(Money amount, UUID orderId, String idempotencyKey) {
        if (failCreates) {
            throw new ProviderUnavailableException("payment provider is unavailable");
        }
        createCalls.incrementAndGet();
        return paymentsByKey.computeIfAbsent(idempotencyKey, key -> {
            var reference = "pi_fake_" + Math.abs(key.hashCode());
            return new ProviderPayment(reference, "secret_" + reference);
        });
    }

    @Override
    public String clientSecretOf(String providerReference) {
        return "secret_" + providerReference;
    }

    @Override
    public ProviderPaymentState retrieve(String providerReference) {
        retrieveCalls.incrementAndGet();
        if (failingRetrievals.contains(providerReference)) {
            throw new ProviderUnavailableException("payment provider is unavailable");
        }
        return statesByReference.getOrDefault(
            providerReference, new ProviderPaymentState(ProviderPaymentStateStatus.PENDING, 0, "XOF"));
    }

    @Override
    public CancelResult cancelPayment(String providerReference) {
        if (crashingCancelReferences.contains(providerReference)) {
            throw new IllegalStateException("unexpected provider response");
        }
        if (failCancels) {
            throw new ProviderUnavailableException("payment provider is unavailable");
        }
        cancelledReferences.add(providerReference);
        return nextCancelResult;
    }

    @Override
    public ProviderRefund refund(String providerReference, Money amount, String idempotencyKey) {
        attemptedRefundKeys.add(idempotencyKey);
        if (failRefunds || failingRefundKeys.contains(idempotencyKey)) {
            throw new ProviderUnavailableException("payment provider is unavailable");
        }
        if (crashingRefundKeys.contains(idempotencyKey)) {
            throw new IllegalStateException("unexpected provider response");
        }
        if (!inFlightRefundKeys.add(idempotencyKey)) {
            throw new ProviderUnavailableException("payment provider is unavailable");
        }
        try {
            refundKeys.add(idempotencyKey);
            var refund = refundsByKey.computeIfAbsent(idempotencyKey,
                key -> new ProviderRefund("re_fake_" + Math.abs(key.hashCode()), refundsSucceedImmediately));
            onRefundCreated.accept(refund);
            return refund;
        } finally {
            inFlightRefundKeys.remove(idempotencyKey);
        }
    }

    @Override
    public PaymentEvent parseWebhook(byte[] rawBody, String signatureHeader) {
        if (!VALID_SIGNATURE.equals(signatureHeader)) {
            throw new InvalidWebhookException("invalid webhook signature");
        }
        var parts = new String(rawBody, StandardCharsets.UTF_8).split("\\|");
        var refundReference = parts.length > 5 && !parts[5].isEmpty() ? parts[5] : null;
        return new PaymentEvent(
            parts[0], PaymentEventType.valueOf(parts[1]), parts[2], Long.parseLong(parts[3]), parts[4], refundReference);
    }

    public static byte[] webhook(String eventId, PaymentEventType type, String reference, long amount, String currency) {
        return webhook(eventId, type, reference, amount, currency, "");
    }

    public static byte[] webhook(
            String eventId, PaymentEventType type, String reference, long amount, String currency, String refundReference) {
        return (eventId + "|" + type + "|" + reference + "|" + amount + "|" + currency + "|" + refundReference)
            .getBytes(StandardCharsets.UTF_8);
    }
}
