package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DocumentType;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverEmergencyContact;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.storage.DocumentStorageService;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.Set;
import java.util.UUID;

@Service
public class DriverSelfProfileService {

    private static final Set<String> ACCEPTED_PHOTO_TYPES = Set.of("image/jpeg", "image/png", "image/webp");

    private final DriverAccountRepository accounts;
    private final DriverProfileRepository profiles;
    private final DocumentStorageService storage;
    private final ApplicationEventPublisher events;

    public DriverSelfProfileService(
            DriverAccountRepository accounts, DriverProfileRepository profiles, DocumentStorageService storage,
            ApplicationEventPublisher events) {
        this.accounts = accounts;
        this.profiles = profiles;
        this.storage = storage;
        this.events = events;
    }

    @Transactional(readOnly = true)
    public DriverSelfProfileView viewOf(UUID driverId) {
        var account = accounts.findById(driverId).orElseThrow(() -> new AccountNotFoundException(driverId.toString()));
        var profile = profileOf(driverId);
        var personal = profile.personalInfo();
        var vehicle = profile.vehicleDetails();
        var contact = profile.emergencyContact();
        return new DriverSelfProfileView(
            account.status(),
            personal == null ? null : personal.firstName(), personal == null ? null : personal.lastName(),
            personal == null ? null : personal.province(), personal == null ? null : personal.city(),
            vehicle == null ? null : vehicle.vehicleType(), vehicle == null ? null : vehicle.plateNumber(),
            vehicle == null ? null : vehicle.color(), profile.documents().profilePhotoUrl(),
            contact == null ? null : contact.name(), contact == null ? null : contact.relationship(),
            contact == null ? null : contact.phone(), contact == null ? null : contact.address());
    }

    @Transactional
    public void update(UUID driverId, SelfProfileChanges changes) {
        var profile = profileOf(driverId);
        try {
            profile.changeContactDetails(
                blankToNull(changes.province()), changes.city().trim(), blankToNull(changes.vehicleColor()),
                new DriverEmergencyContact(
                    changes.emergencyName().trim(), changes.emergencyRelationship().trim(),
                    changes.emergencyPhone().trim(), blankToNull(changes.emergencyAddress())));
        } catch (IllegalArgumentException invalid) {
            throw new DomainException(invalid.getMessage());
        }
        profiles.save(profile);
    }

    @Transactional
    public String replacePhoto(UUID driverId, MultipartFile photo) {
        if (photo.isEmpty() || photo.getContentType() == null || !ACCEPTED_PHOTO_TYPES.contains(photo.getContentType())) {
            throw new DomainException("the photo must be a JPG, PNG or WebP image");
        }
        var profile = profileOf(driverId);
        var url = storage.upload(driverId, DocumentType.PROFILE_PHOTO.name(), photo);
        var previous = profile.replaceProfilePhoto(url);
        profiles.save(profile);
        if (previous != null) {
            events.publishEvent(new DriverProfilePhotoReplaced(previous));
        }
        return url;
    }

    private DriverProfile profileOf(UUID driverId) {
        return profiles.findByAccountId(driverId).orElseThrow(() -> new AccountNotFoundException(driverId.toString()));
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
