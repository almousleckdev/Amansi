package com.amansi.vendormanagement.application;

import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platform.api.StateTransitions;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.OwnerIdentity;
import com.amansi.vendormanagement.domain.VendorDocumentType;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.time.Duration;
import java.util.List;
import java.util.UUID;

@Service
public class VendorApplicationResubmissionService {

    private static final String BUSINESS_RESOURCE = "Business";
    private static final Duration SIGNED_DOCUMENT_URL_TTL = Duration.ofMinutes(5);

    private final VendorStaffAccountAuthRepository staffAccounts;
    private final BusinessRepository businesses;
    private final BusinessCategorySelector categorySelector;
    private final DocumentStorageService storageService;
    private final AdminActionAuditor auditor;
    private final BusinessPhoneCheck phoneCheck;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public VendorApplicationResubmissionService(
            VendorStaffAccountAuthRepository staffAccounts, BusinessRepository businesses,
            BusinessCategorySelector categorySelector, DocumentStorageService storageService, AdminActionAuditor auditor,
            BusinessPhoneCheck phoneCheck, ApplicationEventPublisher events, Clock clock) {
        this.events = events;
        this.staffAccounts = staffAccounts;
        this.businesses = businesses;
        this.categorySelector = categorySelector;
        this.storageService = storageService;
        this.auditor = auditor;
        this.phoneCheck = phoneCheck;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public VendorApplicationView viewOf(UUID staffAccountId) {
        var account = ownerAccount(staffAccountId);
        var business = businessOf(account);
        var categoryIds = businesses.findCategoryIds(business.id());
        var identity = account.ownerIdentity();
        return new VendorApplicationView(
            business.status(), business.rejectionReason(), business.canResubmit(), business.resubmissionCount(),
            business.legalName(), business.displayName(), business.businessPhoneNumber().value(),
            business.businessEmail().value(), business.businessType(),
            categoryIds.isEmpty() ? null : categoryIds.get(0),
            categoryIds.isEmpty() ? List.of() : categoryIds.subList(1, categoryIds.size()),
            signed(business.certificateDocumentUrl()), business.logoUrl(),
            identity == null ? null : identity.fullName(), identity == null ? null : identity.idDocumentType(),
            identity == null ? null : signed(identity.idFrontUrl()), identity == null ? null : signed(identity.idBackUrl()));
    }

    @Transactional
    public void resubmit(UUID staffAccountId, VendorResubmission resubmission) {
        var account = ownerAccount(staffAccountId);
        var business = businessOf(account);
        var now = clock.instant();

        var additionalIds = categorySelector.additionalOf(
            resubmission.primaryCategoryId(), resubmission.additionalCategoryIds());

        business.reviseRegistration(
            resubmission.legalName(), resubmission.displayName(), resubmission.businessPhoneNumber(),
            resubmission.businessEmail(), resubmission.businessType(), now);
        phoneCheck.requireUnused(business.id(), resubmission.businessPhoneNumber());
        replaceWhenProvided(resubmission.certificate(), VendorDocumentType.BUSINESS_CERTIFICATE, business.id().value())
            .ifPresent(url -> business.attachCertificate(url, now));
        replaceWhenProvided(resubmission.logo(), VendorDocumentType.BUSINESS_LOGO, business.id().value())
            .ifPresent(url -> business.attachLogo(url, now));
        account.recordOwnerIdentity(reviseIdentity(account, resubmission));

        StateTransitions.run(() -> business.resubmit(now));
        businesses.save(business);
        businesses.saveCategories(business.id(), resubmission.primaryCategoryId(), additionalIds);
        staffAccounts.save(account);
        auditor.recordSystem("BUSINESS_RESUBMITTED", BUSINESS_RESOURCE, business.id().value().toString(), null);
        events.publishEvent(new VendorApplicationSubmitted(
            business.id().value(), business.displayName(), business.businessEmail().value()));
    }

    private OwnerIdentity reviseIdentity(VendorStaffAccount account, VendorResubmission resubmission) {
        var current = account.ownerIdentity();
        var front = replaceWhenProvided(resubmission.ownerIdFront(), VendorDocumentType.OWNER_ID_FRONT, account.id())
            .orElseGet(() -> current == null ? null : current.idFrontUrl());
        var back = replaceWhenProvided(resubmission.ownerIdBack(), VendorDocumentType.OWNER_ID_BACK, account.id())
            .orElseGet(() -> current == null ? null : current.idBackUrl());
        return new OwnerIdentity(resubmission.ownerFullName(), resubmission.ownerIdDocumentType(), front, back);
    }

    private java.util.Optional<String> replaceWhenProvided(
            @Nullable MultipartFile file, VendorDocumentType type, UUID ownerId) {
        if (file == null || file.isEmpty()) {
            return java.util.Optional.empty();
        }
        var storedReference = type.sensitive()
            ? storageService.uploadSensitive(ownerId, type.name(), file)
            : storageService.upload(ownerId, type.name(), file);
        return java.util.Optional.of(storedReference);
    }

    private @Nullable String signed(@Nullable String storedReference) {
        return storageService.signedUrlFor(storedReference, SIGNED_DOCUMENT_URL_TTL);
    }

    private VendorStaffAccount ownerAccount(UUID staffAccountId) {
        var account = staffAccounts.findById(staffAccountId)
            .orElseThrow(() -> new AccountNotFoundException(staffAccountId.toString()));
        if (!account.isLinkedToBusiness() || account.role() != VendorStaffRole.OWNER) {
            throw new DomainException("only the business owner can manage the application");
        }
        return account;
    }

    private Business businessOf(VendorStaffAccount account) {
        return businesses.findById(account.businessId())
            .orElseThrow(() -> new AccountNotFoundException(account.id().toString()));
    }
}
