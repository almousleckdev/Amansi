package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverAccountDeletionService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/driver")
public class DriverAccountDeletionController {

    private final DriverAccountDeletionService service;

    public DriverAccountDeletionController(DriverAccountDeletionService service) {
        this.service = service;
    }

    @PostMapping({"/account/delete", "/auth/account/delete"})
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@RequestBody DriverAccountDeletionRequest request) {
        var driverId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.deleteOwnAccount(driverId, request.password());
    }
}
