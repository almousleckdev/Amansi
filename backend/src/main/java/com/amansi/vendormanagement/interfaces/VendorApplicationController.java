package com.amansi.vendormanagement.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.vendormanagement.application.VendorApplicationResubmissionService;
import com.amansi.vendormanagement.application.VendorResubmission;
import com.amansi.vendormanagement.domain.IdDocumentType;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/application")
public class VendorApplicationController {

    private final VendorApplicationResubmissionService service;

    public VendorApplicationController(VendorApplicationResubmissionService service) {
        this.service = service;
    }

    @GetMapping
    public VendorApplicationResponse get() {
        return VendorApplicationResponse.from(service.viewOf(currentStaffAccountId()));
    }

    @PutMapping(consumes = "multipart/form-data")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void resubmit(
            @RequestParam String legalName,
            @RequestParam String displayName,
            @RequestParam String businessPhoneNumber,
            @RequestParam String businessEmail,
            @RequestParam BusinessType businessType,
            @RequestParam UUID primaryCategoryId,
            @RequestParam(required = false) List<UUID> categoryIds,
            @RequestParam String ownerFullName,
            @RequestParam IdDocumentType ownerIdDocumentType,
            @RequestPart(required = false) MultipartFile certificate,
            @RequestPart(required = false) MultipartFile logo,
            @RequestPart(required = false) MultipartFile ownerIdFront,
            @RequestPart(required = false) MultipartFile ownerIdBack) {
        service.resubmit(currentStaffAccountId(), new VendorResubmission(
            legalName, displayName, PhoneNumber.of(businessPhoneNumber), Email.of(businessEmail), businessType,
            primaryCategoryId, categoryIds != null ? categoryIds : List.of(), ownerFullName, ownerIdDocumentType,
            certificate, logo, ownerIdFront, ownerIdBack));
    }

    private UUID currentStaffAccountId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
