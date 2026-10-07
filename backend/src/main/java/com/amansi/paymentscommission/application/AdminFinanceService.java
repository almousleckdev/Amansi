package com.amansi.paymentscommission.application;

import com.amansi.cartordering.application.OrderLabelQuery;
import com.amansi.paymentscommission.domain.PaymentLedgerTotals;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PlatformPaymentLedger;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.ReportPeriod;
import org.springframework.stereotype.Service;

import java.util.EnumSet;
import java.util.Set;

@Service
public class AdminFinanceService {

    private final PlatformPaymentLedger ledger;
    private final OrderLabelQuery labels;

    public AdminFinanceService(PlatformPaymentLedger ledger, OrderLabelQuery labels) {
        this.ledger = ledger;
        this.labels = labels;
    }

    @RequiresPermission(Permission.FINANCE_READ)
    public Page<LedgerLine> transactions(Set<PaymentStatus> statuses, ReportPeriod period, PageRequest pageRequest) {
        var wanted = statuses.isEmpty() ? EnumSet.allOf(PaymentStatus.class) : statuses;
        var page = ledger.page(wanted, period, pageRequest);
        var summaries = labels.ofPlatform(page.items().stream().map(entry -> entry.orderId()).toList());
        return page.map(entry -> new LedgerLine(entry, summaries.get(entry.orderId())));
    }

    @RequiresPermission(Permission.FINANCE_READ)
    public PaymentLedgerTotals totals(ReportPeriod period) {
        return ledger.totals(period);
    }
}
