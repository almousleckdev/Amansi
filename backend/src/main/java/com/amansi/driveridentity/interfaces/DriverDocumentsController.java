package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverDocumentsService;
import com.amansi.driveridentity.domain.DocumentType;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/driver/me/documents")
public class DriverDocumentsController {

    private final DriverDocumentsService service;

    public DriverDocumentsController(DriverDocumentsService service) {
        this.service = service;
    }

    @GetMapping
    public List<DriverDocumentResponse> list() {
        return service.documentsOf(driverId()).stream().map(DriverDocumentResponse::from).toList();
    }

    @PostMapping(value = "/{type}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void renew(
            @PathVariable DocumentType type, @RequestParam("file") MultipartFile file,
            @RequestParam("expiresOn") @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate expiresOn) {
        service.renew(driverId(), type, file, expiresOn);
    }

    @PutMapping("/{type}/expiry")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void setExpiry(@PathVariable DocumentType type, @Valid @RequestBody SetDocumentExpiryRequest request) {
        service.setExpiry(driverId(), type, request.expiresOn());
    }

    private static UUID driverId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
