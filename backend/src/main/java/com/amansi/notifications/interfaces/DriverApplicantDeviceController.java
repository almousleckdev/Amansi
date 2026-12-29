package com.amansi.notifications.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.notifications.application.DeviceTokenService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/driver/profile/push-token")
public class DriverApplicantDeviceController {

    private final DeviceTokenService service;

    public DriverApplicantDeviceController(DeviceTokenService service) {
        this.service = service;
    }

    @PutMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void register(@Valid @RequestBody DeviceTokenRequest request) {
        service.register(
            AuthenticatedActorContext.current().orElseThrow().accountId(), request.token(), request.platform(),
            request.locale());
    }

    @DeleteMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void unregister() {
        service.unregister(AuthenticatedActorContext.current().orElseThrow().accountId());
    }
}
