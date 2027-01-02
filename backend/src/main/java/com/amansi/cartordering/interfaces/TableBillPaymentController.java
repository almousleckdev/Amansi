package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableBillPaymentService;
import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/table-visits/{visitId}")
public class TableBillPaymentController {

    private final TableBillPaymentService service;
    private final TableOrderWindows windows;

    public TableBillPaymentController(TableBillPaymentService service, TableOrderWindows windows) {
        this.service = service;
        this.windows = windows;
    }

    @PostMapping("/payment")
    public TableVisitResponse start(@PathVariable UUID visitId, @Valid @RequestBody PayTableBillRequest request) {
        return TableVisitResponse.from(
            service.start(currentCustomerId(), visitId, request.forTheWholeTable(), request.expectedTotal().toMoney()), windows, currentCustomerId());
    }

    @PostMapping("/payment/cancel")
    public TableVisitResponse cancel(@PathVariable UUID visitId) {
        return TableVisitResponse.from(service.cancel(currentCustomerId(), visitId), windows, currentCustomerId());
    }

    @PostMapping("/cash-request")
    public TableVisitResponse askToPayInCash(
            @PathVariable UUID visitId, @RequestBody(required = false) @Nullable AskForCashRequest request) {
        return TableVisitResponse.from(service.askToPayInCash(
            currentCustomerId(), visitId, request == null || request.forTheWholeTable()), windows, currentCustomerId());
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
