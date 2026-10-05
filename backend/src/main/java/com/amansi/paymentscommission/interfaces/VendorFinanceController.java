package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.VendorFinanceService;
import com.amansi.paymentscommission.interfaces.LedgerResponses.VendorLedgerResponse;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.ReportPeriod;
import org.jspecify.annotations.Nullable;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.Clock;
import java.time.LocalDate;

@RestController
@RequestMapping("/api/v1/vendor/finance")
public class VendorFinanceController {

    private static final int MAX_PAGE_SIZE = 100;

    private final VendorFinanceService service;
    private final Clock clock;

    public VendorFinanceController(VendorFinanceService service, Clock clock) {
        this.service = service;
        this.clock = clock;
    }

    @GetMapping("/transactions")
    public VendorLedgerResponse transactions(
            @RequestParam(required = false) @Nullable String status,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate to,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var period = ReportPeriod.of(from, to, clock);
        return VendorLedgerResponse.of(
            service.transactions(PaymentStatusFilter.parse(status), period, PageRequest.of(page, size, MAX_PAGE_SIZE)),
            service.totals(period));
    }
}
