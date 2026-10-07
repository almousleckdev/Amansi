package com.amansi.paymentscommission.application;

import com.amansi.cartordering.application.OrderLabelQuery;
import com.amansi.paymentscommission.domain.PaymentLedgerTotals;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.TenantPaymentLedger;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.ReportPeriod;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.EnumSet;
import java.util.Set;

@Service
public class VendorFinanceService {

    public static final Set<PaymentStatus> VISIBLE_STATUSES = EnumSet.of(
        PaymentStatus.CAPTURED, PaymentStatus.REFUND_PENDING, PaymentStatus.REFUNDED, PaymentStatus.REFUND_FAILED);

    private final TenantPaymentLedger ledger;
    private final OrderLabelQuery labels;

    public VendorFinanceService(TenantPaymentLedger ledger, OrderLabelQuery labels) {
        this.ledger = ledger;
        this.labels = labels;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.FINANCE_READ)
    public Page<LedgerLine> transactions(Set<PaymentStatus> statuses, ReportPeriod period, PageRequest pageRequest) {
        var wanted = EnumSet.noneOf(PaymentStatus.class);
        wanted.addAll(statuses.isEmpty() ? VISIBLE_STATUSES : statuses);
        wanted.retainAll(VISIBLE_STATUSES);
        var page = ledger.page(wanted, period, pageRequest);
        var summaries = labels.ofRestaurant(page.items().stream().map(entry -> entry.orderId()).toList());
        return page.map(entry -> new LedgerLine(entry, summaries.get(entry.orderId())));
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.FINANCE_READ)
    public PaymentLedgerTotals totals(ReportPeriod period) {
        return ledger.totals(period);
    }
}
