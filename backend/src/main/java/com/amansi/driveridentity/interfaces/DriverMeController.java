package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverMeService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/driver/me")
public class DriverMeController {

    private final DriverMeService service;

    public DriverMeController(DriverMeService service) {
        this.service = service;
    }

    @GetMapping
    public DriverMeResponse get() {
        var driverId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return DriverMeResponse.from(service.of(driverId));
    }
}
