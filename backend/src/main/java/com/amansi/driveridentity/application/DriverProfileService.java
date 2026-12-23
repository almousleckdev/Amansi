package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DocumentType;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.driveridentity.domain.VehicleType;
import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.AccountRemovedException;
import com.amansi.platform.api.StateTransitions;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platform.storage.DocumentStorageService;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.time.Duration;
import java.util.UUID;

@Service
public class DriverProfileService {
    private static final Duration SIGNED_DOCUMENT_URL_TTL = Duration.ofMinutes(5);

    private final DriverProfileRepository repository;
    private final DriverAccountRepository accountRepository;
    private final AdminActionAuditor auditor;
    private final DocumentStorageService storageService;
    private final Clock clock;

    public DriverProfileService(
            DriverProfileRepository repository, DriverAccountRepository accountRepository, AdminActionAuditor auditor,
            DocumentStorageService storageService, Clock clock) {
        this.repository = repository;
        this.accountRepository = accountRepository;
        this.auditor = auditor;
        this.storageService = storageService;
        this.clock = clock;
    }

    @Transactional
    public void updatePersonalInfo(UUID accountId, String firstName, String lastName, String province, String city) {
        var account = accountRepository.findById(accountId)
            .orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
        if (account.isRemoved()) {
            throw new AccountRemovedException("this driver account has been removed");
        }
        var profile = repository.findByAccountId(accountId)
            .orElseGet(() -> DriverProfile.startFor(accountId, clock.instant()));
        profile.updatePersonalInfo(firstName, lastName, province, city);
        repository.save(profile);
    }

    @Transactional
    public void updateDetails(UUID accountId, String nationalIdNumber, VehicleType vehicleType, String plate, String color) {
        var profile = repository.findByAccountId(accountId).orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
        profile.updateDetails(nationalIdNumber, vehicleType, plate, color);
        repository.save(profile);
    }
    
    @Transactional
    public String uploadDocument(UUID accountId, DocumentType type, MultipartFile file) {
        var profile = repository.findByAccountId(accountId).orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
        var storedReference = type.sensitive()
            ? storageService.uploadSensitive(accountId, type.name(), file)
            : storageService.upload(accountId, type.name(), file);
        profile.attachDocument(type, storedReference);
        repository.save(profile);
        return storageService.signedUrlFor(storedReference, SIGNED_DOCUMENT_URL_TTL);
    }

    @Transactional
    public void submitProfile(UUID accountId) {
        var profile = repository.findByAccountId(accountId).orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
        var account = accountRepository.findByIdForUpdate(accountId)
            .orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
        var resubmitting = account.status() == DriverAccountStatus.REJECTED;
        if (resubmitting) {
            StateTransitions.run(account::resubmit);
        }
        profile.submit(clock.instant());
        repository.save(profile);
        if (resubmitting) {
            accountRepository.save(account);
            auditor.recordSystem("DRIVER_RESUBMITTED", "DriverAccount", accountId.toString(), null);
        }
    }

    @Transactional(readOnly = true)
    public DriverProfileView viewOf(UUID accountId) {
        var account = accountRepository.findById(accountId)
            .orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
        var profile = repository.findByAccountId(accountId).orElse(null);
        if (profile == null) {
            return new DriverProfileView(
                account.status(), account.statusReason(), account.canResubmit(), account.resubmissionCount(), false,
                null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null,
                false, false, false, false);
        }
        var personal = profile.personalInfo();
        var vehicle = profile.vehicleDetails();
        var documents = profile.documents();
        var contact = profile.emergencyContact();
        var consents = profile.legalConsents();
        return new DriverProfileView(
            account.status(), account.statusReason(), account.canResubmit(), account.resubmissionCount(),
            profile.submitted(),
            personal == null ? null : personal.firstName(), personal == null ? null : personal.lastName(),
            personal == null ? null : personal.province(), personal == null ? null : personal.city(),
            documents.nationalIdNumber(), vehicle == null ? null : vehicle.vehicleType(),
            vehicle == null ? null : vehicle.plateNumber(), vehicle == null ? null : vehicle.color(),
            documents.profilePhotoUrl(), signed(documents.nationalIdFrontUrl()), signed(documents.nationalIdBackUrl()),
            signed(documents.drivingLicenseFrontUrl()), signed(documents.drivingLicenseBackUrl()),
            signed(documents.vehicleRegistrationUrl()),
            contact == null ? null : contact.name(), contact == null ? null : contact.relationship(),
            contact == null ? null : contact.phone(),
            consents.acceptedTermsAt() != null, consents.acceptedPrivacyAt() != null,
            consents.acceptedCodeOfConductAt() != null, consents.declaredGoodStanding());
    }

    private @Nullable String signed(@Nullable String storedReference) {
        return storageService.signedUrlFor(storedReference, SIGNED_DOCUMENT_URL_TTL);
    }

    @Transactional
    public void updateEmergencyContact(UUID accountId, String name, String relationship, String phone, String address) {
        var profile = repository.findByAccountId(accountId).orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
        profile.updateEmergencyContact(name, relationship, phone, address);
        repository.save(profile);
    }

    @Transactional
    public void acceptConsents(UUID accountId, boolean terms, boolean privacy, boolean codeOfConduct, boolean goodStanding) {
        var profile = repository.findByAccountId(accountId).orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
        var now = clock.instant();
        if (terms) profile.acceptTerms(now);
        if (privacy) profile.acceptPrivacy(now);
        if (codeOfConduct) profile.acceptCodeOfConduct(now);
        if (goodStanding) profile.declareGoodStanding();
        repository.save(profile);
    }
}
