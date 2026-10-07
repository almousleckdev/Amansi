package com.amansi.paymentscommission.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.ReportPeriod;

import java.util.Set;

public interface PaymentLedger {

    Page<PaymentLedgerEntry> page(Set<PaymentStatus> statuses, ReportPeriod period, PageRequest pageRequest);

    PaymentLedgerTotals totals(ReportPeriod period);
}
