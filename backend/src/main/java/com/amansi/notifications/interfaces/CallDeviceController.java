package com.amansi.notifications.interfaces;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.notifications.application.CallDeviceService;
import com.amansi.notifications.domain.CallApp;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping({"/api/v1/customer/devices/call-token", "/api/v1/driver/devices/call-token"})
public class CallDeviceController {

    private final CallDeviceService service;

    CallDeviceController(CallDeviceService service) {
        this.service = service;
    }

    @PutMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void register(@Valid @RequestBody CallDeviceRequest request) {
        var actor = AuthenticatedActorContext.current().orElseThrow();
        service.register(
            actor.accountId(), actor.actorType() == ActorType.DRIVER ? CallApp.RIDER : CallApp.CUSTOMER, request.platform(),
            request.token(), request.environment());
    }

    @DeleteMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void unregister() {
        service.unregister(AuthenticatedActorContext.current().orElseThrow().accountId());
    }
}
