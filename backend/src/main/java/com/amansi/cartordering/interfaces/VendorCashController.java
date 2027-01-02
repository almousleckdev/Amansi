package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.CashDeskService;
import com.amansi.cartordering.application.TableCashService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ReasonRequest;
import com.amansi.sharedkernel.ReportPeriod;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.Clock;
import java.time.LocalDate;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor")
public class VendorCashController {

    private final CashDeskService desk;
    private final TableCashService cash;
    private final Clock clock;

    public VendorCashController(CashDeskService desk, TableCashService cash, Clock clock) {
        this.desk = desk;
        this.cash = cash;
        this.clock = clock;
    }

    @PostMapping("/table-visits/{visitId}/cash")
    public CashCollectionResponse collect(@PathVariable UUID visitId, @Valid @RequestBody CollectCashRequest request) {
        var tendered = request.tendered();
        return CashCollectionResponse.from(desk.collect(
            currentStaff(), visitId, request.amount().toMoney(), tendered == null ? null : tendered.toMoney(), request.requestId(),
            request.personId()));
    }

    @PostMapping("/table-visits/{visitId}/cash/{collectionId}/reverse")
    public CashCollectionResponse reverse(
            @PathVariable UUID visitId, @PathVariable UUID collectionId, @Valid @RequestBody ReasonRequest request) {
        return CashCollectionResponse.from(cash.reverse(currentStaff(), visitId, collectionId, request.reason()));
    }

    @GetMapping("/finance/cash")
    public CashFiguresResponse figures(
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate to) {
        var period = ReportPeriod.of(from, to, clock);
        return CashFiguresResponse.of(period, cash.figures(period));
    }

    private static UUID currentStaff() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
