package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.CashCollection;
import com.amansi.cartordering.domain.CashFigures;
import com.amansi.cartordering.domain.CashRepository;
import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableBillPayment;
import com.amansi.cartordering.domain.TableBillPaymentRepository;
import com.amansi.cartordering.domain.TableCompanyRepository;
import com.amansi.cartordering.domain.TableOrderRepository;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.cartordering.domain.TableVisitRepository;
import com.amansi.platform.api.RequestAlreadyUsedException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.ReportPeriod;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Service
public class TableCashService {

    private final TableVisitRepository visits;
    private final TableOrderRepository orders;
    private final CashRepository cash;
    private final TableBillPaymentRepository payments;
    private final TableCompanyRepository company;
    private final Clock clock;

    public TableCashService(
            TableVisitRepository visits, TableOrderRepository orders, CashRepository cash,
            TableBillPaymentRepository payments, TableCompanyRepository company, Clock clock) {
        this.visits = visits;
        this.orders = orders;
        this.cash = cash;
        this.payments = payments;
        this.company = company;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.CASH_COLLECT)
    public Optional<UUID> paymentToStop(UUID visitId, Money expected, UUID requestId, @Nullable UUID personId) {
        var bill = billOf(visitId, personId);
        if (cash.findByRequestId(visitId, requestId).isPresent() || !bill.dueInCash().equals(expected)) {
            return Optional.empty();
        }
        return payments.openOf(visitId).filter(open -> open.overlaps(bill)).map(TableBillPayment::id);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.CASH_COLLECT)
    public CashCollection collect(
            UUID staffAccountId, UUID visitId, Money expected, @Nullable Money tendered, UUID requestId,
            @Nullable UUID personId) {
        var visit = locked(visitId);
        var recorded = cash.findByRequestId(visitId, requestId);
        if (recorded.isPresent()) {
            return recorded.filter(collection -> collection.isFor(expected, tendered))
                .orElseThrow(RequestAlreadyUsedException::new);
        }
        var bill = billOf(visitId, personId);
        if (payments.openOf(visitId).filter(open -> open.overlaps(bill)).isPresent()) {
            payments.cancelOpenOf(visitId, clock.instant());
        }
        var collection = CashCollection.of(
            visit, bill, expected, tendered, staffAccountId, requestId, clock.instant());
        cash.insert(collection);
        orders.markCollected(collection.orderIds(), collection.collectedAt());
        return collection;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.CASH_COLLECT)
    public CashCollection reverse(UUID staffAccountId, UUID visitId, UUID collectionId, String reason) {
        var visit = locked(visitId);
        var collection = cash.ofVisits(List.of(visitId)).stream().filter(found -> found.id().equals(collectionId)).findFirst()
            .orElseThrow(() -> new ResourceNotFoundException("cash collection not found"));
        if (collection.reversal() != null) {
            return collection;
        }
        var reversal = collection.reverse(visit, reason, staffAccountId, clock.instant());
        cash.insert(collection, reversal);
        orders.markNotCollected(collection.orderIds(), reversal.reversedAt());
        return collection.reversedBy(reversal);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.FINANCE_READ)
    public CashFigures figures(ReportPeriod period) {
        return cash.figures(period.start(), period.endExclusive());
    }

    private TableBill billOf(UUID visitId, @Nullable UUID personId) {
        var bill = new TableBill(orders.ofVisits(List.of(visitId)));
        return personId == null ? bill : bill.orderedBy(company.findPerson(visitId, personId)
            .orElseThrow(() -> new ResourceNotFoundException("person not found")).customerId());
    }

    private TableVisit locked(UUID visitId) {
        return visits.lock(visitId).orElseThrow(() -> new ResourceNotFoundException("table visit not found"));
    }
}
