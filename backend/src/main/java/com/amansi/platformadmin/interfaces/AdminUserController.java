package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.AdminUserService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/users")
public class AdminUserController {

    private final AdminUserService service;

    public AdminUserController(AdminUserService service) {
        this.service = service;
    }

    @GetMapping("/me")
    public AdminMeResponse me() {
        var admin = service.getCurrentAdmin();
        var permissions = AdminActorContext.current().orElseThrow().permissions();
        return AdminMeResponse.from(admin, permissions);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public AdminUserResponse create(@Valid @RequestBody CreateAdminUserRequest request) {
        return AdminUserResponse.from(service.createAdminUser(request.username(), request.password()));
    }

    @PostMapping("/{adminUserId}/roles/{roleId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void assignRole(@PathVariable UUID adminUserId, @PathVariable UUID roleId) {
        service.assignRole(adminUserId, roleId);
    }

    @DeleteMapping("/{adminUserId}/roles/{roleId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void revokeRole(@PathVariable UUID adminUserId, @PathVariable UUID roleId) {
        service.revokeRole(adminUserId, roleId);
    }

    @PostMapping("/{adminUserId}/suspend")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void suspend(@PathVariable UUID adminUserId) {
        service.suspend(adminUserId);
    }

    @PostMapping("/{adminUserId}/reactivate")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reactivate(@PathVariable UUID adminUserId) {
        service.reactivate(adminUserId);
    }
}
