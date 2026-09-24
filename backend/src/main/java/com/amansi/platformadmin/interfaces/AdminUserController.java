package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.AdminUserService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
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

    @PutMapping("/me")
    public AdminMeResponse updateMe(@Valid @RequestBody UpdateOwnProfileRequest request) {
        var admin = service.updateOwnProfile(request.displayName(), request.email(), request.phone());
        return AdminMeResponse.from(admin, AdminActorContext.current().orElseThrow().permissions());
    }

    @PostMapping(value = "/me/avatar", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public AdminMeResponse updateAvatar(@RequestParam("image") MultipartFile image) {
        var admin = service.changeOwnAvatar(image);
        return AdminMeResponse.from(admin, AdminActorContext.current().orElseThrow().permissions());
    }

    @PostMapping("/me/password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void changeOwnPassword(@Valid @RequestBody ChangeOwnPasswordRequest request) {
        service.changeOwnPassword(request.currentPassword(), request.newPassword());
    }

    @GetMapping
    public List<AdminUserSummaryResponse> list() {
        return service.listAdminUsers().stream().map(AdminUserSummaryResponse::from).toList();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public AdminUserResponse create(@Valid @RequestBody CreateAdminUserRequest request) {
        return AdminUserResponse.from(service.createAdminUser(request.username(), request.password(), request.roleIds()));
    }

    @PostMapping("/{adminUserId}/reset-password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void resetPassword(@PathVariable UUID adminUserId, @Valid @RequestBody ResetAdminPasswordRequest request) {
        service.resetPassword(adminUserId, request.password());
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
