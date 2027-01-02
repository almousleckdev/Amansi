package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.CashCollection;
import com.amansi.cartordering.domain.CashRepository;
import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableBillPaymentRepository;
import com.amansi.cartordering.domain.TableCompanyRepository;
import com.amansi.cartordering.domain.TableOrder;
import com.amansi.cartordering.domain.TableOrderRepository;
import com.amansi.cartordering.domain.TableOrderStatus;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.cartordering.domain.TableVisitOutcome;
import com.amansi.cartordering.domain.TableVisitRepository;
import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.function.BiFunction;
import java.util.function.Function;
import java.util.function.UnaryOperator;
import java.util.stream.Collectors;

@Service
public class VendorTableService {

    private final TableVisitRepository visits;
    private final TableOrderRepository orders;
    private final CashRepository cash;
    private final TableBillPaymentRepository payments;
    private final TableCompanyRepository company;
    private final TableCompanyViews views;
    private final CustomerProfileService customers;
    private final TableGifts gifts;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public VendorTableService(
            TableVisitRepository visits, TableOrderRepository orders, CashRepository cash, TableBillPaymentRepository payments,
            TableCompanyRepository company, TableCompanyViews views, CustomerProfileService customers,
            TableGifts gifts, ApplicationEventPublisher events, Clock clock) {
        this.visits = visits;
        this.orders = orders;
        this.cash = cash;
        this.payments = payments;
        this.company = company;
        this.views = views;
        this.customers = customers;
        this.gifts = gifts;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public List<VendorTableOrder> inProgress() {
        var waiting = orders.inProgress();
        var people = customers.summariesOf(waiting.stream().map(TableOrder::customerId).distinct().toList());
        var tables = visits.ofIds(waiting.stream().map(TableOrder::visitId).distinct().toList()).stream()
            .collect(Collectors.toMap(TableVisit::id, Function.identity()));
        return waiting.stream()
            .map(order -> new VendorTableOrder(order, tables.get(order.visitId()), people.get(order.customerId())))
            .toList();
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public List<VendorTableVisit> openAt(UUID locationId) {
        return described(visits.openAt(locationId));
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public Page<VendorTableVisit> closed(@Nullable TableVisitOutcome outcome, PageRequest pageRequest) {
        var page = visits.closedOfBusiness(outcome, pageRequest);
        return new Page<>(described(page.items()), page.page(), page.size(), page.total());
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public VendorTableVisit get(UUID visitId) {
        return describedOne(visits.find(visitId).orElseThrow(VendorTableService::visitNotFound));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorTableVisit accept(UUID orderId) {
        return apply(orderId, order -> order.accept(clock.instant()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorTableVisit reject(UUID orderId, String reason) {
        return apply(orderId, order -> order.reject(clock.instant(), reason));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorTableVisit startPreparing(UUID orderId) {
        return apply(orderId, order -> order.startPreparing(clock.instant()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorTableVisit serve(UUID orderId) {
        return apply(orderId, order -> order.serve(clock.instant()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorTableVisit cancel(UUID orderId, String reason) {
        return apply(orderId, order -> order.cancelByRestaurant(clock.instant(), reason));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorTableVisit free(UUID staffAccountId, UUID visitId) {
        return close(visitId, (visit, bill) -> visit.free(bill, staffAccountId, clock.instant()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public VendorTableVisit closeUnpaid(UUID staffAccountId, UUID visitId, String reason) {
        return close(visitId, (visit, bill) -> visit.closeUnpaid(bill, reason, staffAccountId, clock.instant()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorTableVisit give(UUID staffAccountId, UUID visitId, UUID giftId) {
        var visit = locked(visitId);
        visit.requireOpen();
        gifts.give(giftId, describedOne(visit), staffAccountId);
        return describedOne(visit);
    }

    private VendorTableVisit close(UUID visitId, BiFunction<TableVisit, TableBill, TableVisit> ending) {
        var visit = locked(visitId);
        if (payments.openOf(visitId).isPresent()) {
            throw new ConflictException(
                "a payment is under way at this table", "TABLE_PAYMENT_IN_PROGRESS", Map.of());
        }
        var bill = new TableBill(orders.ofVisits(List.of(visitId)));
        var closed = ending.apply(visit, bill);
        visits.close(closed);
        events.publishEvent(TableVisitEnded.of(closed, bill));
        return describedOne(closed);
    }

    private VendorTableVisit apply(UUID orderId, UnaryOperator<TableOrder> transition) {
        var visitId = orders.find(orderId).map(TableOrder::visitId).orElseThrow(VendorTableService::orderNotFound);
        var visit = locked(visitId);
        var order = orders.find(orderId).filter(found -> found.status() != TableOrderStatus.PENDING_PAYMENT)
            .orElseThrow(VendorTableService::orderNotFound);
        var changed = transition.apply(order);
        if (!orders.update(changed, order.status())) {
            throw new ConflictException("this order changed, please refresh", "TABLE_ORDER_CHANGED", Map.of());
        }
        events.publishEvent(TableOrderAnswered.of(changed));
        return describedOne(visit);
    }

    private TableVisit locked(UUID visitId) {
        return visits.lock(visitId).orElseThrow(VendorTableService::visitNotFound);
    }

    private VendorTableVisit describedOne(TableVisit visit) {
        return described(List.of(visit)).getFirst();
    }

    private List<VendorTableVisit> described(List<TableVisit> found) {
        var ids = found.stream().map(TableVisit::id).toList();
        var people = customers.summariesOf(found.stream().map(TableVisit::customerId).distinct().toList());
        var companies = views.described(company.ofVisits(ids, clock.instant()));
        var received = cash.ofVisits(ids).stream().collect(Collectors.groupingBy(CashCollection::visitId));
        var offered = gifts.readyAt(found, companies);
        return TableVisitViews.of(found, orders, payments).stream()
            .map(view -> new VendorTableVisit(
                view.visit(), view.bill(), view.openPayment() != null,
                received.getOrDefault(view.visit().id(), List.of()), people.get(view.visit().customerId()),
                Objects.requireNonNull(companies.get(view.visit().id())),
                offered.getOrDefault(view.visit().id(), List.of())))
            .toList();
    }

    private static ResourceNotFoundException orderNotFound() {
        return new ResourceNotFoundException("order not found");
    }

    private static ResourceNotFoundException visitNotFound() {
        return new ResourceNotFoundException("table visit not found");
    }
}
