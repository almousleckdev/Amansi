package com.amansi.paymentscommission.application;

import com.amansi.cartordering.application.OrderTipQuery;
import com.amansi.cartordering.application.TippableOrder;
import com.amansi.deliverydispatch.application.DeliveryDriverQuery;
import com.amansi.paymentscommission.domain.CancelResult;
import com.amansi.paymentscommission.domain.PaymentProvider;
import com.amansi.paymentscommission.domain.Tip;
import com.amansi.paymentscommission.domain.TipPolicy;
import com.amansi.paymentscommission.domain.TipRepository;
import com.amansi.paymentscommission.domain.TipStatus;
import com.amansi.paymentscommission.domain.TipSystemRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;

@Service
public class TipService {

    public static final String NOT_DELIVERED = "TIP_ORDER_NOT_DELIVERED";
    public static final String NO_RIDER = "TIP_NO_RIDER";
    public static final String WINDOW_CLOSED = "TIP_WINDOW_CLOSED";
    public static final String ALREADY_GIVEN = "TIP_ALREADY_GIVEN";

    private final OrderTipQuery orders;
    private final DeliveryDriverQuery deliveries;
    private final TipRepository tips;
    private final TipSystemRepository system;
    private final TipSettlement settlement;
    private final PaymentProvider provider;
    private final TransactionTemplate adminTransaction;
    private final Clock clock;
    private final String providerName;

    TipService(
            OrderTipQuery orders, DeliveryDriverQuery deliveries, TipRepository tips, TipSystemRepository system,
            TipSettlement settlement, PaymentProvider provider,
            @Qualifier("adminTransactionTemplate") TransactionTemplate adminTransaction, Clock clock,
            @Value("${amansi.payments.provider:stripe}") String providerName) {
        this.orders = orders;
        this.deliveries = deliveries;
        this.tips = tips;
        this.system = system;
        this.settlement = settlement;
        this.provider = provider;
        this.adminTransaction = adminTransaction;
        this.clock = clock;
        this.providerName = providerName.toUpperCase(Locale.ROOT);
    }

    public OrderTipStatus statusOf(UUID customerId, UUID orderId) {
        var order = orders.deliveredOrderOf(customerId, orderId).orElse(null);
        var current = tips.findCurrent(orderId, customerId);
        var captured = current.filter(tip -> tip.status() == TipStatus.CAPTURED).orElse(null);
        if (captured != null) {
            return new OrderTipStatus(TipEligibility.refused(ALREADY_GIVEN, null), captured);
        }
        if (order == null) {
            return new OrderTipStatus(TipEligibility.refused(NOT_DELIVERED, null), null);
        }
        var expiresAt = order.deliveredAt().plus(TipPolicy.WINDOW);
        if (deliveries.driverOfDeliveredOrder(orderId).isEmpty()) {
            return new OrderTipStatus(TipEligibility.refused(NO_RIDER, expiresAt), null);
        }
        if (!clock.instant().isBefore(expiresAt)) {
            return new OrderTipStatus(TipEligibility.refused(WINDOW_CLOSED, expiresAt), null);
        }
        return new OrderTipStatus(TipEligibility.allowed(expiresAt), current.orElse(null));
    }

    public StartedTip start(UUID customerId, UUID orderId, Money amount) {
        Tip.requireAllowedAmount(amount);
        var order = orders.deliveredOrderOf(customerId, orderId)
            .orElseThrow(() -> new ConflictException("only a delivered order can be tipped", NOT_DELIVERED, Map.of()));
        requireOpenWindow(order);
        var driverId = deliveries.driverOfDeliveredOrder(orderId)
            .orElseThrow(() -> new ConflictException("this order had no rider to tip", NO_RIDER, Map.of()));
        var existing = tips.findCurrent(orderId, customerId);
        if (existing.isPresent()) {
            var current = existing.get();
            if (current.status() == TipStatus.CAPTURED) {
                throw alreadyGiven();
            }
            if (current.status() == TipStatus.PENDING && current.amount().equals(amount)) {
                return started(current);
            }
            if (current.status() == TipStatus.PENDING) {
                retire(current);
            }
        }
        return begin(order, driverId, amount);
    }

    public Tip confirm(UUID customerId, UUID orderId) {
        var current = tips.findCurrent(orderId, customerId)
            .orElseThrow(() -> new ResourceNotFoundException("tip not found"));
        return settlement.settle(current.id());
    }

    public Page<Tip> history(UUID customerId, PageRequest pageRequest) {
        return tips.pageOfCaptured(customerId, pageRequest);
    }

    private StartedTip begin(TippableOrder order, UUID driverId, Money amount) {
        var tipId = UUID.randomUUID();
        var created = provider.createPayment(amount, order.orderId(), "tip-" + tipId);
        var tip = Tip.start(
            tipId, order.orderId(), order.reference(), order.customerId(), driverId, order.businessId(),
            order.businessName(), amount, providerName, created.reference(), clock.instant());
        if (!tips.insert(tip)) {
            throw new ConflictException("the tip changed while it was being started, please try again");
        }
        return new StartedTip(tip.id(), tip.status(), tip.amount(), created.clientSecret());
    }

    private StartedTip started(Tip tip) {
        return new StartedTip(tip.id(), tip.status(), tip.amount(), provider.clientSecretOf(tip.providerReference()));
    }

    private void retire(Tip pending) {
        var result = provider.cancelPayment(pending.providerReference());
        if (result == CancelResult.ALREADY_SUCCEEDED) {
            settlement.settle(pending.id());
            throw alreadyGiven();
        }
        adminTransaction.executeWithoutResult(status -> system.findByIdForUpdate(pending.id())
            .filter(locked -> locked.status() == TipStatus.PENDING)
            .ifPresent(locked -> {
                locked.fail(clock.instant());
                system.save(locked);
            }));
    }

    private void requireOpenWindow(TippableOrder order) {
        if (!clock.instant().isBefore(order.deliveredAt().plus(TipPolicy.WINDOW))) {
            throw new ConflictException("the time to tip this order has passed", WINDOW_CLOSED, Map.of());
        }
    }

    private static ConflictException alreadyGiven() {
        return new ConflictException("this order has already been tipped", ALREADY_GIVEN, Map.of());
    }
}
