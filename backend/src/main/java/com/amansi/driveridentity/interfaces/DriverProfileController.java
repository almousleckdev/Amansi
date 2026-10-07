package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverProfileService;
import com.amansi.driveridentity.domain.DocumentType;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/driver/profile")
public class DriverProfileController {
    private final DriverProfileService service;

    public DriverProfileController(DriverProfileService service) {
        this.service = service;
    }

    @GetMapping
    public DriverProfileResponse get() {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return DriverProfileResponse.from(service.viewOf(accountId));
    }

    @PutMapping("/personal-info")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void updatePersonalInfo(@Valid @RequestBody UpdatePersonalInfoRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.updatePersonalInfo(accountId, request.firstName(), request.lastName(), request.province(), request.city());
    }

    @PutMapping("/details")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void updateDetails(@Valid @RequestBody UpdateVehicleDetailsRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.updateDetails(accountId, request.nationalIdNumber(), request.vehicleType(), request.vehiclePlateNumber(), request.vehicleColor());
    }
    
    @PostMapping(value = "/documents", consumes = "multipart/form-data")
    public Map<String, String> uploadDocument(
        @RequestParam("type") DocumentType type,
        @RequestPart("file") MultipartFile file) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        String url = service.uploadDocument(accountId, type, file);
        return Map.of("url", url);
    }

    @PostMapping("/submit")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void submitProfile() {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.submitProfile(accountId);
    }

    @PutMapping("/emergency-contact")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void updateEmergencyContact(@Valid @RequestBody UpdateEmergencyContactRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.updateEmergencyContact(accountId, request.name(), request.relationship(), request.phone(), request.address());
    }

    @PutMapping("/consents")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void updateConsents(@Valid @RequestBody UpdateConsentsRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.acceptConsents(accountId, request.terms(), request.privacy(), request.codeOfConduct(), request.goodStanding());
    }
}
