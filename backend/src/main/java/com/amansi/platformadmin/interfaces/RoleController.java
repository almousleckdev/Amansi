package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.RoleService;
import com.amansi.platformadmin.domain.Permission;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/roles")
public class RoleController {

    private final RoleService service;

    public RoleController(RoleService service) {
        this.service = service;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public RoleResponse create(@Valid @RequestBody CreateRoleRequest request) {
        return RoleResponse.from(service.createRole(request.name(), request.description()));
    }

    @GetMapping
    public List<RoleResponse> list() {
        return service.listRoles().stream().map(RoleResponse::from).toList();
    }

    @PutMapping("/{roleId}/permissions")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void replacePermissions(@PathVariable UUID roleId, @Valid @RequestBody ReplaceRolePermissionsRequest request) {
        service.replacePermissions(roleId, request.permissions());
    }

    @PutMapping("/{roleId}/permissions/{permission}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void grantPermission(@PathVariable UUID roleId, @PathVariable Permission permission) {
        service.grantPermission(roleId, permission);
    }

    @DeleteMapping("/{roleId}/permissions/{permission}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void revokePermission(@PathVariable UUID roleId, @PathVariable Permission permission) {
        service.revokePermission(roleId, permission);
    }
}
