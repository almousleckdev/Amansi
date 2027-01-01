package com.amansi.vendormanagement.interfaces;

import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.application.BusinessAdminService;
import com.amansi.vendormanagement.application.CashPolicyService;
import com.amansi.vendormanagement.application.VendorStaffService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/staff")
public class VendorStaffController {

    private final VendorStaffService service;
    private final BusinessAdminService businessAdminService;
    private final CashPolicyService cash;

    public VendorStaffController(VendorStaffService service, BusinessAdminService businessAdminService, CashPolicyService cash) {
        this.cash = cash;
        this.service = service;
        this.businessAdminService = businessAdminService;
    }

    @GetMapping("/me")
    public VendorStaffSelfResponse me() {
        var account = service.getCurrentStaffAccount();
        var business = businessAdminService.getCurrentBusiness();
        return VendorStaffSelfResponse.from(account, business, cash.grantedTo(account));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public VendorStaffResponse invite(@Valid @RequestBody InviteStaffRequest request) {
        var account = service.inviteStaff(
            currentBusinessId(), PhoneNumber.of(request.phoneNumber()), request.password(), request.role(),
            request.locationScope().toDomain());
        return VendorStaffResponse.from(account);
    }

    @GetMapping
    public List<VendorStaffResponse> list() {
        return service.listForBusiness(currentBusinessId()).stream().map(VendorStaffResponse::from).toList();
    }

    @PutMapping("/{staffAccountId}/role")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void changeRole(@PathVariable UUID staffAccountId, @Valid @RequestBody ChangeRoleRequest request) {
        service.changeRole(staffAccountId, request.role());
    }

    @PostMapping("/{staffAccountId}/deactivate")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deactivate(@PathVariable UUID staffAccountId) {
        service.deactivate(staffAccountId);
    }

    @PostMapping("/{staffAccountId}/reset-password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void resetPassword(@PathVariable UUID staffAccountId, @Valid @RequestBody ResetStaffPasswordRequest request) {
        service.resetPassword(staffAccountId, request.password());
    }

    @DeleteMapping("/{staffAccountId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void remove(@PathVariable UUID staffAccountId) {
        service.remove(staffAccountId);
    }

    @PostMapping("/me/password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void changeOwnPassword(@Valid @RequestBody ChangeOwnPasswordRequest request) {
        service.changeOwnPassword(request.currentPassword(), request.newPassword());
    }

    @PostMapping("/{staffAccountId}/reactivate")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reactivate(@PathVariable UUID staffAccountId) {
        service.reactivate(staffAccountId);
    }

    @PutMapping("/{staffAccountId}/location-scope")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void changeLocationScope(@PathVariable UUID staffAccountId, @Valid @RequestBody LocationScopeRequest request) {
        service.changeLocationScope(staffAccountId, request.toDomain());
    }

    private TenantId currentBusinessId() {
        return TenantContext.current().orElseThrow(MissingTenantContextException::new);
    }
}
