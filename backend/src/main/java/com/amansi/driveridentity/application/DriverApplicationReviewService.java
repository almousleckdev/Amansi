package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.api.StateTransitions;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;
import java.util.function.Consumer;

@Service
public class DriverApplicationReviewService {

    private final DriverAccountRepository accountRepository;
    private final DriverProfileRepository profileRepository;
    private final AdminActionAuditor auditor;

    public DriverApplicationReviewService(
            DriverAccountRepository accountRepository, DriverProfileRepository profileRepository,
            AdminActionAuditor auditor) {
        this.accountRepository = accountRepository;
        this.profileRepository = profileRepository;
        this.auditor = auditor;
    }

    @RequiresPermission(Permission.DRIVER_READ)
    public List<DriverApplicationSummary> list() {
        return accountRepository.findAll().stream()
            .map(account -> summaryOf(account, profileRepository.findByAccountId(account.id()).orElse(null)))
            .sorted(Comparator.comparing(DriverApplicationSummary::createdAt).reversed())
            .toList();
    }

    @RequiresPermission(Permission.DRIVER_READ)
    public DriverApplicationDetail detail(UUID driverAccountId) {
        var account = findAccount(driverAccountId);
        var profile = profileRepository.findByAccountId(driverAccountId).orElse(null);

        if (profile == null) {
            return new DriverApplicationDetail(summaryOf(account, null), null, null, null, null);
        }

        var documents = profile.documents();
        var vehicle = profile.vehicleDetails();
        var contact = profile.emergencyContact();
        var consents = profile.legalConsents();

        return new DriverApplicationDetail(
            summaryOf(account, profile),
            vehicle == null ? null : new Vehicle(vehicle.vehicleType().name(), vehicle.plateNumber(), vehicle.color()),
            new Documents(
                documents.nationalIdNumber(), documents.profilePhotoUrl(), documents.nationalIdFrontUrl(),
                documents.nationalIdBackUrl(), documents.drivingLicenseFrontUrl(), documents.drivingLicenseBackUrl(),
                documents.vehicleRegistrationUrl(), documents.commercialPermitUrl(), documents.insuranceUrl()),
            contact == null ? null : new EmergencyContact(contact.name(), contact.relationship(), contact.phone(), contact.address()),
            new Consents(
                consents.acceptedTermsAt(), consents.acceptedPrivacyAt(), consents.acceptedCodeOfConductAt(),
                consents.declaredGoodStanding()));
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
    }

    @RequiresPermission(Permission.DRIVER_REJECT)
    @Transactional
    public void reject(UUID driverAccountId, String reason) {
        transition("DRIVER_REJECTED", findAccount(driverAccountId), account -> account.reject(reason), reason);
    }

    @RequiresPermission(Permission.DRIVER_SUSPEND)
    @Transactional
    public void suspend(UUID driverAccountId, String reason) {
        transition("DRIVER_SUSPENDED", findAccount(driverAccountId), account -> account.suspend(reason), reason);
    }

    @RequiresPermission(Permission.DRIVER_REACTIVATE)
    @Transactional
    public void reactivate(UUID driverAccountId) {
        transition("DRIVER_REACTIVATED", findAccount(driverAccountId), DriverAccount::reactivate, null);
    }

    @RequiresPermission(Permission.DRIVER_DEACTIVATE)
    @Transactional
    public void deactivate(UUID driverAccountId, String reason) {
        transition("DRIVER_DEACTIVATED", findAccount(driverAccountId), account -> account.deactivate(reason), reason);
    }

    @RequiresPermission(Permission.DRIVER_DELETE)
    @Transactional
    public void delete(UUID driverAccountId, String reason) {
        transition("DRIVER_DELETED", findAccount(driverAccountId), account -> account.delete(reason), reason);
    }

    private void transition(String auditAction, DriverAccount account, Consumer<DriverAccount> action, @Nullable String reason) {
        StateTransitions.run(() -> action.accept(account));
        accountRepository.save(account);
        auditor.record(auditAction, "DriverAccount", account.id().toString(), reason);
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
            profile == null ? null : profile.submittedAt(), account.createdAt());
    }

    public record DriverApplicationSummary(
        UUID id, String phoneNumber, @Nullable String fullName, @Nullable String city, @Nullable String province,
        DriverAccountStatus status, @Nullable String statusReason, boolean submitted,
        @Nullable Instant submittedAt, Instant createdAt) {
    }

    public record Vehicle(String vehicleType, @Nullable String plateNumber, @Nullable String color) {
    }

    public record Documents(
        @Nullable String nationalIdNumber, @Nullable String profilePhotoUrl, @Nullable String nationalIdFrontUrl,
        @Nullable String nationalIdBackUrl, @Nullable String drivingLicenseFrontUrl,
        @Nullable String drivingLicenseBackUrl, @Nullable String vehicleRegistrationUrl,
        @Nullable String commercialPermitUrl, @Nullable String insuranceUrl) {
    }

    public record EmergencyContact(String name, String relationship, String phone, @Nullable String address) {
    }

    public record Consents(
        @Nullable Instant acceptedTermsAt, @Nullable Instant acceptedPrivacyAt,
        @Nullable Instant acceptedCodeOfConductAt, boolean declaredGoodStanding) {
    }

    public record DriverApplicationDetail(
        DriverApplicationSummary summary, @Nullable Vehicle vehicle, @Nullable Documents documents,
        @Nullable EmergencyContact emergencyContact, @Nullable Consents consents) {
    }
}
