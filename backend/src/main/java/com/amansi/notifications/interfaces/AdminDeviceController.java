package com.amansi.notifications.interfaces;

import com.amansi.notifications.application.DeviceTokenService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import com.amansi.platformadmin.application.AuditLogService;

@RestController
@RequestMapping("/api/v1/admin/devices/push-token")
public class AdminDeviceController {

    private final DeviceTokenService service;
    private final AuditLogService admins;

    public AdminDeviceController(DeviceTokenService service, AuditLogService admins) {
        this.service = service;
        this.admins = admins;
    }

    @PutMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void register(@Valid @RequestBody DeviceTokenRequest request) {
        service.register(admins.currentAdminId(), request.token(), request.platform(), request.locale());
    }

    @DeleteMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void unregister() {
        service.unregister(admins.currentAdminId());
    }
}
