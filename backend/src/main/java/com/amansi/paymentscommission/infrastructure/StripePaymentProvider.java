package com.amansi.paymentscommission.infrastructure;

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
import com.stripe.exception.InvalidRequestException;
import com.stripe.exception.StripeException;
import com.stripe.model.Event;
import com.stripe.model.PaymentIntent;
import com.stripe.model.Refund;
import com.stripe.model.StripeObject;
import com.stripe.net.RequestOptions;
import com.stripe.net.Webhook;
import com.stripe.param.PaymentIntentCreateParams;
import com.stripe.param.RefundCreateParams;
import org.jspecify.annotations.Nullable;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.nio.charset.StandardCharsets;
import java.util.Locale;
import java.util.UUID;

public class StripePaymentProvider implements PaymentProvider {

    private static final Logger LOGGER = LoggerFactory.getLogger(StripePaymentProvider.class);
    private static final String UNAVAILABLE_MESSAGE = "payment provider is unavailable";
    private static final String INVALID_WEBHOOK_MESSAGE = "invalid webhook signature";
    private static final String SUCCEEDED = "succeeded";
    private static final String CANCELED = "canceled";
    private static final String FAILED = "failed";

    private final String secretKey;
    private final String webhookSecret;
    private final @Nullable String apiBase;

    public StripePaymentProvider(String secretKey, String webhookSecret, @Nullable String apiBase) {
        this.secretKey = secretKey;
        this.webhookSecret = webhookSecret;
        this.apiBase = apiBase;
    }

    @Override
    public ProviderPayment createPayment(Money amount, UUID orderId, String idempotencyKey) {
        var params = PaymentIntentCreateParams.builder()
            .setAmount(amount.amountMinorUnits())
            .setCurrency(amount.currency().name().toLowerCase(Locale.ROOT))
            .setAutomaticPaymentMethods(
                PaymentIntentCreateParams.AutomaticPaymentMethods.builder().setEnabled(true).build())
            .putMetadata("order_id", orderId.toString())
            .build();
        try {
            var intent = PaymentIntent.create(params, options(idempotencyKey));
            return new ProviderPayment(intent.getId(), intent.getClientSecret());
        } catch (StripeException e) {
            throw unavailable(e);
        }
    }

    @Override
    public String clientSecretOf(String providerReference) {
        try {
            return PaymentIntent.retrieve(providerReference, options(null)).getClientSecret();
        } catch (StripeException e) {
            throw unavailable(e);
        }
    }

    @Override
    public ProviderPaymentState retrieve(String providerReference) {
        try {
            var intent = PaymentIntent.retrieve(providerReference, options(null));
            return new ProviderPaymentState(
                statusOf(intent.getStatus()), intent.getAmount(), intent.getCurrency().toUpperCase(Locale.ROOT));
        } catch (StripeException e) {
            throw unavailable(e);
        }
    }

    private static ProviderPaymentStateStatus statusOf(String stripeStatus) {
        return switch (stripeStatus) {
            case SUCCEEDED -> ProviderPaymentStateStatus.SUCCEEDED;
            case CANCELED -> ProviderPaymentStateStatus.CANCELLED;
            default -> ProviderPaymentStateStatus.PENDING;
        };
    }

    @Override
    public CancelResult cancelPayment(String providerReference) {
        try {
            PaymentIntent.retrieve(providerReference, options(null)).cancel(options(null));
            return CancelResult.CANCELLED;
        } catch (InvalidRequestException e) {
            return resolveCancelConflict(providerReference, e);
        } catch (StripeException e) {
            throw unavailable(e);
        }
    }

    @Override
    public ProviderRefund refund(String providerReference, Money amount, String idempotencyKey) {
        var params = RefundCreateParams.builder()
            .setPaymentIntent(providerReference)
            .setAmount(amount.amountMinorUnits())
            .build();
        try {
            var refund = Refund.create(params, options(idempotencyKey));
            return new ProviderRefund(refund.getId(), SUCCEEDED.equals(refund.getStatus()));
        } catch (StripeException e) {
            throw unavailable(e);
        }
    }

    @Override
    public PaymentEvent parseWebhook(byte[] rawBody, @Nullable String signatureHeader) {
        if (signatureHeader == null || signatureHeader.isBlank()) {
            throw new InvalidWebhookException(INVALID_WEBHOOK_MESSAGE);
        }
        Event event;
        try {
            event = Webhook.constructEvent(new String(rawBody, StandardCharsets.UTF_8), signatureHeader, webhookSecret);
        } catch (StripeException | RuntimeException e) {
            throw new InvalidWebhookException(INVALID_WEBHOOK_MESSAGE);
        }
        try {
            return toPaymentEvent(event);
        } catch (StripeException | RuntimeException e) {
            LOGGER.warn("verified webhook event {} of type {} could not be read: {}",
                event.getId(), event.getType(), e.getClass().getSimpleName());
            throw new ProviderUnavailableException(UNAVAILABLE_MESSAGE);
        }
    }

    private CancelResult resolveCancelConflict(String providerReference, InvalidRequestException original) {
        try {
            var status = PaymentIntent.retrieve(providerReference, options(null)).getStatus();
            if (SUCCEEDED.equals(status)) {
                return CancelResult.ALREADY_SUCCEEDED;
            }
            if (CANCELED.equals(status)) {
                return CancelResult.CANCELLED;
            }
            throw unavailable(original);
        } catch (StripeException e) {
            throw unavailable(e);
        }
    }

    private PaymentEvent toPaymentEvent(Event event) throws StripeException {
        var type = event.getType();
        if (type == null) {
            return ignored(event);
        }
        return switch (type) {
            case "payment_intent.succeeded" -> paymentEvent(event, PaymentEventType.PAYMENT_SUCCEEDED);
            case "payment_intent.payment_failed" -> paymentEvent(event, PaymentEventType.PAYMENT_FAILED);
            case "payment_intent.canceled" -> paymentEvent(event, PaymentEventType.PAYMENT_CANCELLED);
            case "refund.updated" -> refundUpdated(event);
            case "refund.failed" -> refundEvent(event, PaymentEventType.REFUND_FAILED);
            default -> ignored(event);
        };
    }

    private PaymentEvent refundUpdated(Event event) throws StripeException {
        var refund = (Refund) dataObject(event);
        var status = refund.getStatus();
        if (SUCCEEDED.equals(status)) {
            return refundEvent(event, refund, PaymentEventType.REFUND_SUCCEEDED);
        }
        if (FAILED.equals(status) || CANCELED.equals(status)) {
            return refundEvent(event, refund, PaymentEventType.REFUND_FAILED);
        }
        return ignored(event);
    }

    private PaymentEvent paymentEvent(Event event, PaymentEventType type) throws StripeException {
        var intent = (PaymentIntent) dataObject(event);
        return new PaymentEvent(event.getId(), type, intent.getId(), amountOf(intent, type), intent.getCurrency(), null);
    }

    private long amountOf(PaymentIntent intent, PaymentEventType type) {
        var received = intent.getAmountReceived();
        if (type == PaymentEventType.PAYMENT_SUCCEEDED && received != null) {
            return received;
        }
        return valueOf(intent.getAmount());
    }

    private PaymentEvent refundEvent(Event event, PaymentEventType type) throws StripeException {
        return refundEvent(event, (Refund) dataObject(event), type);
    }

    private PaymentEvent refundEvent(Event event, Refund refund, PaymentEventType type) {
        return new PaymentEvent(event.getId(), type, refund.getPaymentIntent(), valueOf(refund.getAmount()),
            refund.getCurrency(), refund.getId());
    }

    private PaymentEvent ignored(Event event) {
        return new PaymentEvent(event.getId(), PaymentEventType.IGNORED, "", 0, "", null);
    }

    private StripeObject dataObject(Event event) throws StripeException {
        return event.getDataObjectDeserializer().deserializeUnsafe();
    }

    private long valueOf(@Nullable Long amount) {
        return amount == null ? 0 : amount;
    }

    private RequestOptions options(@Nullable String idempotencyKey) {
        if (secretKey.isBlank()) {
            throw new ProviderUnavailableException(UNAVAILABLE_MESSAGE);
        }
        var builder = RequestOptions.builder().setApiKey(secretKey);
        if (idempotencyKey != null) {
            builder.setIdempotencyKey(idempotencyKey);
        }
        if (apiBase != null) {
            builder.setBaseUrl(apiBase);
        }
        return builder.build();
    }

    private ProviderUnavailableException unavailable(StripeException cause) {
        return new ProviderUnavailableException(UNAVAILABLE_MESSAGE, cause);
    }
}
