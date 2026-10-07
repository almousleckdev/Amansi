package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.AdminReportService;
import com.amansi.cartordering.interfaces.BalancesResponse;
import com.amansi.cartordering.interfaces.CommissionsResponse;
import com.amansi.cartordering.interfaces.OverviewResponse;
import com.amansi.cartordering.interfaces.PlatformSalesResponse;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.ReportPeriod;
import org.jspecify.annotations.Nullable;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.Clock;
import java.time.LocalDate;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin")
public class AdminReportController {

    private static final int MAX_PAGE_SIZE = 100;

    private final AdminReportService service;
    private final Clock clock;

    public AdminReportController(AdminReportService service, Clock clock) {
        this.service = service;
        this.clock = clock;
    }

    @GetMapping("/analytics/overview")
    public OverviewResponse overview(
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate to) {
        return OverviewResponse.of(service.overview(ReportPeriod.of(from, to, clock)));
    }

    @GetMapping("/analytics/sales")
    public PlatformSalesResponse sales(
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate to) {
        return PlatformSalesResponse.of(service.sales(ReportPeriod.of(from, to, clock)));
    }

    @GetMapping("/finance/commissions")
    public CommissionsResponse commissions(
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate to) {
        return CommissionsResponse.of(service.commissions(ReportPeriod.of(from, to, clock)));
    }

    @GetMapping("/finance/payouts")
    public BalancesResponse payouts(
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return BalancesResponse.of(service.balances(PageRequest.of(page, size, MAX_PAGE_SIZE)));
    }

    @GetMapping("/finance/payouts/{businessId}")
    public BusinessPayoutResponse payout(@PathVariable UUID businessId) {
        return BusinessPayoutResponse.of(service.payoutDetail(businessId));
    }

    @GetMapping("/finance/payouts/{businessId}/orders")
    public PayoutOrdersResponse payoutOrders(
            @PathVariable UUID businessId, @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return PayoutOrdersResponse.of(service.payoutOrders(businessId, PageRequest.of(page, size, MAX_PAGE_SIZE)));
    }
}
