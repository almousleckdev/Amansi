package com.amansi.vendormanagement.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.vendormanagement.application.VendorRegistrationService;
import com.amansi.vendormanagement.domain.BusinessVertical;
import com.amansi.vendormanagement.domain.IdDocumentType;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("/api/v1/vendor/registration")
public class VendorRegistrationController {

    private final VendorRegistrationService service;

    public VendorRegistrationController(VendorRegistrationService service) {
        this.service = service;
    }

    @PostMapping(consumes = "multipart/form-data")
    public BusinessRegistrationResponse submitRegistration(
            @RequestParam String legalName,
            @RequestParam String displayName,
            @RequestParam String businessPhoneNumber,
            @RequestParam String businessEmail,
            @RequestParam BusinessVertical vertical,
            @RequestPart MultipartFile certificate,
            @RequestParam String ownerFullName,
            @RequestParam IdDocumentType ownerIdDocumentType,
            @RequestPart MultipartFile ownerIdFront,
            @RequestPart MultipartFile ownerIdBack,
            @RequestParam(required = false) List<String> suggestedCategories) {

        var staffAccountId = AuthenticatedActorContext.current().orElseThrow().accountId();

        var business = service.submitRegistration(
            staffAccountId, legalName, displayName, PhoneNumber.of(businessPhoneNumber), Email.of(businessEmail),
            vertical, certificate, ownerFullName, ownerIdDocumentType, ownerIdFront, ownerIdBack,
            suggestedCategories != null ? suggestedCategories : List.of());

        return BusinessRegistrationResponse.from(business);
    }
}
