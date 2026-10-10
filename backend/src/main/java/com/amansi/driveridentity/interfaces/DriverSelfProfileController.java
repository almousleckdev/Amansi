package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverSelfProfileService;
import com.amansi.driveridentity.application.SelfProfileChanges;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/driver/me/profile")
public class DriverSelfProfileController {

    private final DriverSelfProfileService service;

    public DriverSelfProfileController(DriverSelfProfileService service) {
        this.service = service;
    }

    @GetMapping
    public DriverSelfProfileResponse get() {
        return DriverSelfProfileResponse.from(service.viewOf(driverId()));
    }

    @PutMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void update(@Valid @RequestBody UpdateSelfProfileRequest request) {
        service.update(driverId(), new SelfProfileChanges(
            request.province(), request.city(), request.vehicleColor(), request.emergencyName(),
            request.emergencyRelationship(), request.emergencyPhone(), request.emergencyAddress()));
    }

    @PostMapping(value = "/photo", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public Map<String, String> replacePhoto(@RequestParam("photo") MultipartFile photo) {
        return Map.of("url", service.replacePhoto(driverId(), photo));
    }

    private static UUID driverId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
