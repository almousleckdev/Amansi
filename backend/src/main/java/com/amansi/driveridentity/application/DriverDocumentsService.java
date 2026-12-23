package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DocumentStatus;
import com.amansi.driveridentity.domain.DocumentType;
import com.amansi.driveridentity.domain.DriverDocumentExpiryRepository;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.driveridentity.domain.SupportCategory;
import com.amansi.driveridentity.domain.VehicleType;
import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platformadmin.application.AdminActionAuditor;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@Service
public class DriverDocumentsService {

    private static final Set<String> ACCEPTED_FILE_TYPES = Set.of("image/jpeg", "image/png", "image/webp", "application/pdf");
    private static final int MAX_YEARS_AHEAD = 20;

    private final DriverProfileRepository profiles;
    private final DriverDocumentExpiryRepository expiries;
    private final DocumentStorageService storage;
    private final DriverSupportService support;
    private final AdminActionAuditor auditor;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public DriverDocumentsService(
            DriverProfileRepository profiles, DriverDocumentExpiryRepository expiries, DocumentStorageService storage,
            DriverSupportService support, AdminActionAuditor auditor, ApplicationEventPublisher events, Clock clock) {
        this.profiles = profiles;
        this.expiries = expiries;
        this.storage = storage;
        this.support = support;
        this.auditor = auditor;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public List<DriverDocumentView> documentsOf(UUID driverId) {
        var profile = profileOf(driverId);
        var expiryByType = expiries.expiriesOf(driverId);
        var today = today();
        var views = new ArrayList<DriverDocumentView>();
        for (var type : DocumentType.values()) {
            var uploaded = profile.documents().urlOf(type) != null;
            if (type == DocumentType.PROFILE_PHOTO || !(uploaded || requiredFor(type, profile))) {
                continue;
            }
            var expiresOn = expiryByType.get(type);
            views.add(new DriverDocumentView(type, uploaded, type.renewable(), expiresOn, DocumentStatus.of(uploaded, expiresOn, today)));
        }
        return views;
    }

    @Transactional
    public void renew(UUID driverId, DocumentType type, MultipartFile file, LocalDate expiresOn) {
        requireRenewable(type);
        requireValidExpiry(expiresOn);
        if (file.isEmpty() || file.getContentType() == null || !ACCEPTED_FILE_TYPES.contains(file.getContentType())) {
            throw new DomainException("the document must be a JPG, PNG, WebP or PDF file");
        }
        var profile = profileOf(driverId);
        var url = storage.uploadSensitive(driverId, type.name(), file);
        var previous = profile.renewDocument(type, url);
        profiles.save(profile);
        expiries.save(driverId, type, expiresOn, clock.instant());
        if (previous != null) {
            events.publishEvent(new DriverDocumentReplaced(previous));
        }
        auditor.recordSystem("DRIVER_DOCUMENT_RENEWED", "DriverAccount", driverId.toString(), type.name());
        support.open(driverId, SupportCategory.OTHER, null, "Document renewed by the rider: " + type.name());
    }

    @Transactional
    public void setExpiry(UUID driverId, DocumentType type, LocalDate expiresOn) {
        requireRenewable(type);
        requireValidExpiry(expiresOn);
        if (profileOf(driverId).documents().urlOf(type) == null) {
            throw new DomainException("this document has not been uploaded yet");
        }
        expiries.save(driverId, type, expiresOn, clock.instant());
    }

    private void requireRenewable(DocumentType type) {
        if (!type.renewable()) {
            throw new DomainException("this document can only be changed through a support request");
        }
    }

    private void requireValidExpiry(LocalDate expiresOn) {
        var today = today();
        if (!expiresOn.isAfter(today) || expiresOn.isAfter(today.plusYears(MAX_YEARS_AHEAD))) {
            throw new DomainException("the expiry date must be in the future");
        }
    }

    private static boolean requiredFor(DocumentType type, DriverProfile profile) {
        return switch (type) {
            case NATIONAL_ID_FRONT, NATIONAL_ID_BACK, LICENSE_FRONT, LICENSE_BACK -> true;
            case VEHICLE_REGISTRATION -> profile.vehicleDetails() != null
                && profile.vehicleDetails().vehicleType() != VehicleType.BICYCLE;
            default -> false;
        };
    }

    private LocalDate today() {
        return LocalDate.now(clock.withZone(ZoneOffset.UTC));
    }

    private DriverProfile profileOf(UUID driverId) {
        return profiles.findByAccountId(driverId).orElseThrow(() -> new AccountNotFoundException(driverId.toString()));
    }
}
