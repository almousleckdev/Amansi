package com.amansi.paymentscommission.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.paymentscommission.application.TipService;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/customer/tips")
public class TipHistoryController {

    private static final int MAX_PAGE_SIZE = 50;

    private final TipService service;

    public TipHistoryController(TipService service) {
        this.service = service;
    }

    @GetMapping
    public Page<TipResponse> history(@RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        var customerId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return service.history(customerId, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(TipResponse::from);
    }
}
