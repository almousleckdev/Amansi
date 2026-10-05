package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverSupportService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/driver/support")
public class DriverSupportController {

    private static final int MAX_PAGE_SIZE = 50;

    private final DriverSupportService service;

    public DriverSupportController(DriverSupportService service) {
        this.service = service;
    }

    @GetMapping("/contacts")
    public SupportContactsResponse contacts() {
        return SupportContactsResponse.from(service.contacts());
    }

    @PostMapping("/requests")
    @ResponseStatus(HttpStatus.CREATED)
    public SupportRequestResponse open(@Valid @RequestBody SupportRequestBody body) {
        return SupportRequestResponse.from(
            service.open(currentDriverId(), body.category(), body.deliveryId(), body.message()));
    }

    @GetMapping("/requests")
    public Page<SupportRequestResponse> history(
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.historyOf(currentDriverId(), PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(SupportRequestResponse::from);
    }

    private static UUID currentDriverId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
