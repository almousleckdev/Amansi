package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderSystemRepository;
import com.amansi.cartordering.domain.TableBillPaymentSystemRepository;
import com.amansi.cartordering.domain.TableOrderSystemRepository;
import com.amansi.promotions.application.PromotionUsageService;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;


import java.time.Clock;
import java.util.UUID;

@NamedInterface
@Service
public class OrderPaymentService {

    private final OrderSystemRepository system;
    private final TableOrderSystemRepository tables;
    private final TableBillPaymentSystemRepository bills;
    private final ApplicationEventPublisher events;
    private final PromotionUsageService usage;
    private final Clock clock;

    public OrderPaymentService(
            OrderSystemRepository system, TableOrderSystemRepository tables, TableBillPaymentSystemRepository bills,
            ApplicationEventPublisher events, PromotionUsageService usage, Clock clock) {
        this.tables = tables;
        this.bills = bills;
        this.system = system;
        this.usage = usage;
        this.events = events;
        this.clock = clock;
    }

    @Transactional
    public MarkPaidResult markPaid(UUID orderId) {
        if (system.markPaid(orderId, clock.instant())) {
            usage.consume(orderId);
            tables.find(orderId).map(TableOrderPlaced::of).ifPresent(events::publishEvent);
            system.identityOf(orderId).ifPresent(order -> events.publishEvent(new OrderPaid(order.customerId(), order.businessId(), orderId, order.reference())));
            return MarkPaidResult.PLACED;
        }
        var paidBill = bills.markPaid(orderId, clock.instant());
        if (paidBill.isPresent()) {
            events.publishEvent(TableBillPaid.of(paidBill.get()));
            return MarkPaidResult.PLACED;
        }
        return system.isWaitingForAnswer(orderId) ? MarkPaidResult.ALREADY_PLACED : MarkPaidResult.NOT_PAYABLE;
    }
}
