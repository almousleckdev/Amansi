package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.DriverDaySummaryService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/driver/summary")
public class DriverSummaryController {

    private final DriverDaySummaryService service;

    public DriverSummaryController(DriverDaySummaryService service) {
        this.service = service;
    }

    @GetMapping("/today")
    public DaySummaryResponse today() {
        var driverId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return DaySummaryResponse.from(service.today(driverId));
    }
}
