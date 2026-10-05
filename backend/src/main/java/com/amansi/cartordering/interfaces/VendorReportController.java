package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.VendorReportService;
import com.amansi.cartordering.interfaces.ReportResponses.CustomersResponse;
import com.amansi.cartordering.interfaces.ReportResponses.EarningsResponse;
import com.amansi.cartordering.interfaces.ReportResponses.SalesResponse;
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
@RequestMapping("/api/v1/vendor")
public class VendorReportController {

    private final VendorReportService service;
    private final Clock clock;

    public VendorReportController(VendorReportService service, Clock clock) {
        this.service = service;
        this.clock = clock;
    }

    @GetMapping("/analytics/sales")
    public SalesResponse sales(
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate to) {
        return SalesResponse.of(service.sales(ReportPeriod.of(from, to, clock)));
    }

    @GetMapping("/analytics/customers")
    public CustomersResponse customers(
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate to) {
        return CustomersResponse.of(service.customers(ReportPeriod.of(from, to, clock)));
    }

    @GetMapping("/finance/earnings")
    public EarningsResponse earnings(
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate to) {
        return EarningsResponse.of(service.earnings(ReportPeriod.of(from, to, clock), clock.instant()));
    }
}
