package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.api.StateTransitions;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;
import java.util.function.Consumer;

@Service
public class DriverApplicationReviewService {

    private static final Duration SIGNED_DOCUMENT_URL_TTL = Duration.ofMinutes(5);

    private final DriverAccountRepository accountRepository;
    private final DriverProfileRepository profileRepository;
    private final AdminActionAuditor auditor;
    private final TokenService tokenService;
    private final DocumentStorageService storage;
    private final ApplicationEventPublisher events;

    public DriverApplicationReviewService(
            DriverAccountRepository accountRepository, DriverProfileRepository profileRepository,
            AdminActionAuditor auditor, TokenService tokenService, DocumentStorageService storage,
            ApplicationEventPublisher events) {
        this.accountRepository = accountRepository;
        this.profileRepository = profileRepository;
        this.auditor = auditor;
        this.tokenService = tokenService;
        this.storage = storage;
        this.events = events;
    }

    @RequiresPermission(Permission.DRIVER_READ)
    public List<DriverApplicationSummary> list() {
        return accountRepository.findAll().stream()
            .map(account -> summaryOf(account, profileRepository.findByAccountId(account.id()).orElse(null)))
            .filter(summary -> summary.submitted() || summary.status() != DriverAccountStatus.PENDING_APPROVAL)
            .sorted(Comparator.comparing(DriverApplicationSummary::createdAt).reversed())
            .toList();
    }

    @RequiresPermission(Permission.DRIVER_READ)
    public DriverApplicationDetail detail(UUID driverAccountId) {
        var account = findAccount(driverAccountId);
        var profile = profileRepository.findByAccountId(driverAccountId).orElse(null);

        if (profile == null) {
            return new DriverApplicationDetail(summaryOf(account, null), null, null, null, null, null);
        }

        var documents = profile.documents();
        var vehicle = profile.vehicleDetails();
        var contact = profile.emergencyContact();
        var consents = profile.legalConsents();

        return new DriverApplicationDetail(
            summaryOf(account, profile),
            applicantOf(profile),
            vehicle == null ? null : new DriverApplicationReviewServiceVehicle(vehicle.vehicleType().name(), vehicle.plateNumber(), vehicle.color()),
            new DriverApplicationReviewServiceDocuments(
                documents.nationalIdNumber(), documents.profilePhotoUrl(), signed(documents.nationalIdFrontUrl()),
                signed(documents.nationalIdBackUrl()), signed(documents.drivingLicenseFrontUrl()),
                signed(documents.drivingLicenseBackUrl()), signed(documents.vehicleRegistrationUrl()),
                signed(documents.commercialPermitUrl()), signed(documents.insuranceUrl()),
                signed(documents.healthCertificateUrl())),
            contact == null ? null : new EmergencyContact(contact.name(), contact.relationship(), contact.phone(), contact.address()),
            new DriverApplicationReviewServiceConsents(
                consents.acceptedTermsAt(), consents.acceptedPrivacyAt(), consents.acceptedCodeOfConductAt(),
                consents.declaredGoodStanding()));
    }

    private @Nullable DriverApplicationReviewServiceApplicant applicantOf(DriverProfile profile) {
        var applicant = profile.applicantDetails();
        return applicant == null ? null : new DriverApplicationReviewServiceApplicant(
            applicant.dateOfBirth(), applicant.workType() == null ? null : applicant.workType().name(),
            applicant.gender() == null ? null : applicant.gender().name());
    }

    @RequiresPermission(Permission.DRIVER_APPROVE)
    @Transactional
    public void approve(UUID driverAccountId) {
        var account = findAccount(driverAccountId);
        var profile = profileRepository.findByAccountId(driverAccountId).orElse(null);
        if (account.status() == DriverAccountStatus.PENDING_APPROVAL && (profile == null || !profile.submitted())) {
            throw new DomainException("the driver has not submitted an application yet");
        }
        transition("DRIVER_APPROVED", account, DriverAccount::approve, null);
        events.publishEvent(new DriverApplicationApproved(driverAccountId));
    }

    @RequiresPermission(Permission.DRIVER_REJECT)
    @Transactional
    public void reject(UUID driverAccountId, String reason) {
        rejectApplication(driverAccountId, reason, true);
    }

    @RequiresPermission(Permission.DRIVER_REJECT)
    @Transactional
    public void reject(UUID driverAccountId, String reason, boolean allowResubmission) {
        rejectApplication(driverAccountId, reason, allowResubmission);
    }

    private void rejectApplication(UUID driverAccountId, String reason, boolean allowResubmission) {
        var account = findAccount(driverAccountId);
        transition("DRIVER_REJECTED", account, rejected -> rejected.reject(reason, allowResubmission), reason);
        if (allowResubmission) {
            profileRepository.findByAccountId(driverAccountId).ifPresent(profile -> {
                profile.reopenForCorrections();
                profileRepository.save(profile);
            });
        }
        events.publishEvent(new DriverApplicationRejected(driverAccountId, account.statusReason()));
    }

    @RequiresPermission(Permission.DRIVER_SUSPEND)
    @Transactional
    public void suspend(UUID driverAccountId, String reason) {
        transition("DRIVER_SUSPENDED", findAccount(driverAccountId), account -> account.suspend(reason), reason);
        tokenService.revokeSessions(driverAccountId, ActorType.DRIVER);
        events.publishEvent(new DriverSuspended(driverAccountId, reason));
    }

    @RequiresPermission(Permission.DRIVER_REACTIVATE)
    @Transactional
    public void reactivate(UUID driverAccountId) {
        transition("DRIVER_REACTIVATED", findAccount(driverAccountId), DriverAccount::reactivate, null);
        events.publishEvent(new DriverReactivated(driverAccountId));
    }

    @RequiresPermission(Permission.DRIVER_DEACTIVATE)
    @Transactional
    public void deactivate(UUID driverAccountId, String reason) {
        transition("DRIVER_DEACTIVATED", findAccount(driverAccountId), account -> account.deactivate(reason), reason);
        tokenService.revokeSessions(driverAccountId, ActorType.DRIVER);
        events.publishEvent(new DriverDeactivated(driverAccountId, reason));
    }

    @RequiresPermission(Permission.DRIVER_DELETE)
    @Transactional
    public void delete(UUID driverAccountId, String reason) {
        transition("DRIVER_DELETED", findAccount(driverAccountId), account -> account.delete(reason), reason);
        tokenService.revokeSessions(driverAccountId, ActorType.DRIVER);
    }

    private void transition(String auditAction, DriverAccount account, Consumer<DriverAccount> action, @Nullable String reason) {
        StateTransitions.run(() -> action.accept(account));
        accountRepository.save(account);
        auditor.record(auditAction, "DriverAccount", account.id().toString(), reason);
    }

    private @Nullable String signed(@Nullable String storedReference) {
        return storage.signedUrlFor(storedReference, SIGNED_DOCUMENT_URL_TTL);
    }

    private DriverAccount findAccount(UUID driverAccountId) {
        return accountRepository.findById(driverAccountId)
            .orElseThrow(() -> new ResourceNotFoundException("driver account not found: " + driverAccountId));
    }

    private static DriverApplicationSummary summaryOf(DriverAccount account, @Nullable DriverProfile profile) {
        var personal = profile == null ? null : profile.personalInfo();
        return new DriverApplicationSummary(
            account.id(), account.phoneNumber().value(),
            personal == null ? null : personal.firstName() + " " + personal.lastName(),
            personal == null ? null : personal.city(), personal == null ? null : personal.province(),
            account.status(), account.statusReason(), profile != null && profile.submitted(),
            profile == null ? null : profile.submittedAt(), account.resubmissionCount(), account.resubmissionAllowed(),
            account.createdAt());
    }

}
