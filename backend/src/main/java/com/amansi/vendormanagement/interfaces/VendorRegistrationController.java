package com.amansi.vendormanagement.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.vendormanagement.application.VendorRegistrationService;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.vendormanagement.domain.IdDocumentType;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/registration")
public class VendorRegistrationController {

    private final VendorRegistrationService service;

    public VendorRegistrationController(VendorRegistrationService service) {
        this.service = service;
    }

    @PostMapping(consumes = "multipart/form-data")
    public BusinessRegistrationResponse submitRegistration(
            @RequestParam String password,
            @RequestParam String legalName,
            @RequestParam String displayName,
            @RequestParam String businessPhoneNumber,
            @RequestParam String businessEmail,
            @RequestParam BusinessType businessType,
            @RequestPart MultipartFile certificate,
            @RequestParam String ownerFullName,
            @RequestParam IdDocumentType ownerIdDocumentType,
            @RequestPart MultipartFile ownerIdFront,
            @RequestPart MultipartFile ownerIdBack,
            @RequestPart(required = false) MultipartFile logo,
            @RequestParam UUID primaryCategoryId,
            @RequestParam(required = false) List<UUID> categoryIds,
            @RequestParam(required = false) List<String> suggestedCategories,
            @RequestParam(required = false) LoginDevice device) {

        var staffAccountId = AuthenticatedActorContext.current().orElseThrow().accountId();

        var result = service.submitRegistration(
            staffAccountId, password, legalName, displayName, PhoneNumber.of(businessPhoneNumber), Email.of(businessEmail),
            businessType, certificate, ownerFullName, ownerIdDocumentType, ownerIdFront, ownerIdBack,
            logo, primaryCategoryId, categoryIds != null ? categoryIds : List.of(),
            suggestedCategories != null ? suggestedCategories : List.of(),
            LoginDevice.slotOf(device));

        return BusinessRegistrationResponse.from(result);
    }
}
