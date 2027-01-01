package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.CashCollection;
import com.amansi.cartordering.domain.CashFigures;
import com.amansi.cartordering.domain.CashRepository;
import com.amansi.cartordering.domain.TableBill;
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
import java.util.UUID;

@Service
public class TableCashService {

    private final TableVisitRepository visits;
    private final TableOrderRepository orders;
    private final CashRepository cash;
    private final Clock clock;

    public TableCashService(TableVisitRepository visits, TableOrderRepository orders, CashRepository cash, Clock clock) {
        this.visits = visits;
        this.orders = orders;
        this.cash = cash;
        this.clock = clock;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.CASH_COLLECT)
    public CashCollection collect(
            UUID staffAccountId, UUID visitId, Money expected, @Nullable Money tendered, UUID requestId) {
        var visit = locked(visitId);
        var recorded = cash.findByRequestId(visitId, requestId);
        if (recorded.isPresent()) {
            return recorded.filter(collection -> collection.isFor(expected, tendered))
                .orElseThrow(RequestAlreadyUsedException::new);
        }
        var bill = new TableBill(orders.ofVisits(List.of(visitId)));
        var collection = CashCollection.of(visit, bill, expected, tendered, staffAccountId, requestId, clock.instant());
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

    private TableVisit locked(UUID visitId) {
        return visits.lock(visitId).orElseThrow(() -> new ResourceNotFoundException("table visit not found"));
    }
}
