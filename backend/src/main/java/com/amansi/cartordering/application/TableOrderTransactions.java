package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderReference;
import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableBillPaymentRepository;
import com.amansi.cartordering.domain.TableOrder;
import com.amansi.cartordering.domain.TableOrderDraft;
import com.amansi.cartordering.domain.TableOrderRepository;
import com.amansi.cartordering.domain.TableOrderStatus;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.cartordering.domain.TableVisitRepository;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.RequestAlreadyUsedException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.random.RandomGenerator;

@Service
public class TableOrderTransactions {

    private static final int MAX_REFERENCE_ATTEMPTS = 5;

    private final TableVisitRepository visits;
    private final TableOrderRepository orders;
    private final TableBillPaymentRepository payments;
    private final RandomGenerator random;
    private final Clock clock;
    private final ApplicationEventPublisher events;

    public TableOrderTransactions(
            TableVisitRepository visits, TableOrderRepository orders, TableBillPaymentRepository payments,
            RandomGenerator random, Clock clock, ApplicationEventPublisher events) {
        this.visits = visits;
        this.orders = orders;
        this.payments = payments;
        this.random = random;
        this.clock = clock;
        this.events = events;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Optional<PlacedAtTable> recorded(UUID customerId, TableOrderRequest request) {
        return findRecorded(customerId, request);
    }

    @Transactional
    @CustomerScoped
    public PlacedAtTable open(UUID customerId, TableVisit wanted, TableOrderDraft draft, TableOrderRequest request) {
        if (visits.open(wanted)) {
            return place(wanted, draft, request);
        }
        var own = visits.findOpenOfCustomer(customerId, wanted.locationId())
            .orElseThrow(() -> new ConflictException("this table is already in use", "TABLE_IN_USE", Map.of()));
        if (!own.tableId().equals(wanted.tableId())) {
            throw new ConflictException(
                "another table is still open for this customer", "TABLE_VISIT_ELSEWHERE", Map.of("table", own.tableNumber()));
        }
        return addTo(own.id(), draft, request);
    }

    @Transactional
    @CustomerScoped
    public PlacedAtTable add(UUID customerId, UUID visitId, TableOrderDraft draft, TableOrderRequest request) {
        return addTo(visitId, draft, request);
    }

    private PlacedAtTable addTo(UUID visitId, TableOrderDraft draft, TableOrderRequest request) {
        var visit = visits.lock(visitId).orElseThrow(() -> new ResourceNotFoundException("table visit not found"));
        var recorded = findRecorded(visit.customerId(), request);
        if (recorded.isPresent()) {
            return recorded.get();
        }
        visit.requireOpen();
        new TableBill(orders.ofVisits(List.of(visitId))).requireRoomFor(draft.payment());
        visits.forgetCashRequest(visitId);
        return place(visit, draft, request);
    }

    private Optional<PlacedAtTable> findRecorded(UUID customerId, TableOrderRequest request) {
        var recorded = orders.findByRequestId(customerId, request.requestId());
        if (recorded.filter(order -> !order.isFor(request.payment(), request.expectedTotal())).isPresent()) {
            throw new RequestAlreadyUsedException();
        }
        return recorded.map(order -> new PlacedAtTable(order.visitId(), order.id()));
    }

    private PlacedAtTable place(TableVisit visit, TableOrderDraft draft, TableOrderRequest request) {
        var now = clock.instant();
        for (int attempt = 0; attempt < MAX_REFERENCE_ATTEMPTS; attempt++) {
            var order = TableOrder.place(visit, draft, OrderReference.generate(random), now);
            if (orders.insert(order, request.requestId())) {
                if (order.status() == TableOrderStatus.PLACED) {
                    events.publishEvent(new TableOrderPlaced(
                        visit.businessId(), visit.customerId(), order.id(), visit.id(), order.reference(), visit.tableNumber()));
                }
                return new PlacedAtTable(visit.id(), order.id());
            }
        }
        throw new IllegalStateException("could not generate a unique order reference");
    }

    @Transactional
    @CustomerScoped
    public UUID cancel(UUID customerId, UUID orderId) {
        var visitId = orders.find(orderId).map(TableOrder::visitId).orElseThrow(TableOrderTransactions::orderNotFound);
        var visit = visits.lock(visitId).orElseThrow(TableOrderTransactions::orderNotFound);
        var order = orders.find(orderId).orElseThrow(TableOrderTransactions::orderNotFound);
        var previous = order.status();
        if (!orders.update(order.cancelByCustomer(clock.instant()), previous)) {
            throw new ConflictException("this order changed, please refresh", "TABLE_ORDER_CHANGED", Map.of());
        }
        if (previous == TableOrderStatus.PLACED) {
            events.publishEvent(new TableOrderCancelledByCustomer(
                order.businessId(), orderId, visitId, order.reference(), visit.tableNumber()));
        }
        return visitId;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Optional<TableOrder> findOrder(UUID customerId, UUID orderId) {
        return orders.find(orderId);
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public TableVisitView get(UUID customerId, UUID visitId) {
        var visit = visits.find(visitId).orElseThrow(() -> new ResourceNotFoundException("table visit not found"));
        return TableVisitViews.of(List.of(visit), orders, payments).getFirst();
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public List<TableVisitView> open(UUID customerId) {
        return TableVisitViews.of(visits.openOfCustomer(customerId), orders, payments);
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public Page<TableVisitView> list(UUID customerId, PageRequest pageRequest) {
        var page = visits.ofCustomer(customerId, pageRequest);
        return new Page<>(TableVisitViews.of(page.items(), orders, payments), page.page(), page.size(), page.total());
    }

    private static ResourceNotFoundException orderNotFound() {
        return new ResourceNotFoundException("order not found");
    }
}
