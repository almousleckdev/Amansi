package com.amansi.vendormanagement.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.SessionSlot;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platformadmin.application.CategorySuggestionService;
import com.amansi.platformadmin.domain.CategorySuggestionKind;
import com.amansi.sharedkernel.RawPassword;
import org.springframework.security.crypto.password.PasswordEncoder;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.vendormanagement.domain.IdDocumentType;
import com.amansi.vendormanagement.domain.OwnerIdentity;
import com.amansi.vendormanagement.domain.VendorDocumentType;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@Service
public class VendorRegistrationService {

    private final VendorStaffAccountAuthRepository staffAccountRepository;
    private final UnregisteredVendorAccounts unregisteredAccounts;
    private final BusinessRepository businessRepository;
    private final BusinessCategorySelector categorySelector;
    private final CategorySuggestionService categorySuggestionService;
    private final DocumentStorageService storageService;
    private final TokenService tokenService;
    private final PasswordEncoder passwordEncoder;
    private final BusinessPhoneCheck phoneCheck;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public VendorRegistrationService(
            VendorStaffAccountAuthRepository staffAccountRepository, UnregisteredVendorAccounts unregisteredAccounts,
            BusinessRepository businessRepository,
            BusinessCategorySelector categorySelector, CategorySuggestionService categorySuggestionService,
            DocumentStorageService storageService,
            TokenService tokenService, PasswordEncoder passwordEncoder, BusinessPhoneCheck phoneCheck,
            ApplicationEventPublisher events, Clock clock) {
        this.events = events;
        this.staffAccountRepository = staffAccountRepository;
        this.unregisteredAccounts = unregisteredAccounts;
        this.businessRepository = businessRepository;
        this.categorySelector = categorySelector;
        this.categorySuggestionService = categorySuggestionService;
        this.storageService = storageService;
        this.tokenService = tokenService;
        this.passwordEncoder = passwordEncoder;
        this.phoneCheck = phoneCheck;
        this.clock = clock;
    }

    @Transactional
    public VendorRegistrationResult submitRegistration(
            UUID staffAccountId, String password, String legalName, String displayName, PhoneNumber businessPhoneNumber,
            Email businessEmail, BusinessType businessType, MultipartFile certificateFile,
            String ownerFullName, IdDocumentType ownerIdDocumentType,
            MultipartFile ownerIdFrontFile, MultipartFile ownerIdBackFile,
            @Nullable MultipartFile logoFile, UUID primaryCategoryId, List<UUID> additionalCategoryIds,
            List<String> suggestedCategories, SessionSlot sessionSlot) {

        var staffAccount = staffAccountRepository.findById(staffAccountId)
            .filter(found -> !found.isRemoved())
            .orElseThrow(() -> new InvalidCredentialsException("this account no longer exists"));
        if (staffAccount.isLinkedToBusiness()) {
            throw new DomainException("vendor staff account is already linked to a business");
        }

        requireDocument(certificateFile, "business certificate");
        requireDocument(ownerIdFrontFile, "front of the owner's identity document");
        requireDocument(ownerIdBackFile, "back of the owner's identity document");
        var rawPassword = RawPassword.of(password);
        phoneCheck.requireUnused(null, businessPhoneNumber);

        var additionalIds = categorySelector.additionalOf(primaryCategoryId, additionalCategoryIds);

        var now = clock.instant();
        var business = Business.registerPendingReview(legalName, displayName, businessPhoneNumber, businessEmail, businessType, now);

        String certificateUrl = storageService.uploadSensitive(
            business.id().value(), VendorDocumentType.BUSINESS_CERTIFICATE.name(), certificateFile);
        business.attachCertificate(certificateUrl, now);

        if (logoFile != null && !logoFile.isEmpty()) {
            business.attachLogo(
                storageService.upload(business.id().value(), VendorDocumentType.BUSINESS_LOGO.name(), logoFile), now);
        }

        String idFrontUrl = storageService.uploadSensitive(
            staffAccount.id(), VendorDocumentType.OWNER_ID_FRONT.name(), ownerIdFrontFile);
        String idBackUrl = storageService.uploadSensitive(
            staffAccount.id(), VendorDocumentType.OWNER_ID_BACK.name(), ownerIdBackFile);
        var ownerIdentity = new OwnerIdentity(ownerFullName, ownerIdDocumentType, idFrontUrl, idBackUrl);
        var passwordHash = passwordEncoder.encode(rawPassword.value());
        unregisteredAccounts.whileLocked(staffAccountId, owner -> {
            owner.recordOwnerIdentity(ownerIdentity);
            owner.setPasswordHash(passwordHash);
            owner.linkToBusiness(business.id());
            business.assignOwner(owner.id(), now);
            businessRepository.save(business);
            staffAccountRepository.save(owner);
            businessRepository.saveCategories(business.id(), primaryCategoryId, additionalIds);
            return owner;
        });

        for (String suggestion : suggestedCategories) {
            categorySuggestionService.submit(CategorySuggestionKind.BUSINESS, suggestion, business.id().value());
        }

        events.publishEvent(new VendorApplicationSubmitted(business.id().value(), displayName, businessEmail.value()));

        var tokenPair = tokenService.issueTokenPair(staffAccount.id(), ActorType.VENDOR_STAFF, sessionSlot);
        return new VendorRegistrationResult(business, tokenPair);
    }

    private static void requireDocument(MultipartFile file, String label) {
        if (file.isEmpty()) {
            throw new DomainException("the " + label + " is required");
        }
    }

}
