package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.DriverPresenceService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/driver/presence")
public class DriverPresenceController {

    private final DriverPresenceService service;

    public DriverPresenceController(DriverPresenceService service) {
        this.service = service;
    }

    @GetMapping
    public PresenceResponse get() {
        return PresenceResponse.from(service.presenceOf(currentDriverId()));
    }

    @PostMapping("/online")
    public PresenceResponse goOnline(@Valid @RequestBody LocationReportRequest request) {
        return PresenceResponse.from(service.goOnline(currentDriverId(), request.toFix()));
    }

    @PostMapping("/offline")
    public PresenceResponse goOffline() {
        return PresenceResponse.from(service.goOffline(currentDriverId()));
    }

    @PutMapping("/location")
    public PresenceResponse reportLocation(@Valid @RequestBody LocationReportRequest request) {
        return PresenceResponse.from(service.reportLocation(currentDriverId(), request.toFix()));
    }

    private static UUID currentDriverId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
