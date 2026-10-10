package com.amansi.vendormanagement.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platformadmin.application.CategoryQueryService;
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
import java.util.stream.Stream;

@Service
public class VendorRegistrationService {

    private final VendorStaffAccountAuthRepository staffAccountRepository;
    private final BusinessRepository businessRepository;
    private final BusinessCategorySelector categorySelector;
    private final CategorySuggestionService categorySuggestionService;
    private final DocumentStorageService storageService;
    private final TokenService tokenService;
    private final PasswordEncoder passwordEncoder;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public VendorRegistrationService(
            VendorStaffAccountAuthRepository staffAccountRepository, BusinessRepository businessRepository,
            BusinessCategorySelector categorySelector, CategorySuggestionService categorySuggestionService,
            DocumentStorageService storageService,
            TokenService tokenService, PasswordEncoder passwordEncoder, ApplicationEventPublisher events, Clock clock) {
        this.events = events;
        this.staffAccountRepository = staffAccountRepository;
        this.businessRepository = businessRepository;
        this.categorySelector = categorySelector;
        this.categorySuggestionService = categorySuggestionService;
        this.storageService = storageService;
        this.tokenService = tokenService;
        this.passwordEncoder = passwordEncoder;
        this.clock = clock;
    }

    @Transactional
    public VendorRegistrationResult submitRegistration(
            UUID staffAccountId, String password, String legalName, String displayName, PhoneNumber businessPhoneNumber,
            Email businessEmail, BusinessType businessType, MultipartFile certificateFile,
            String ownerFullName, IdDocumentType ownerIdDocumentType,
            MultipartFile ownerIdFrontFile, MultipartFile ownerIdBackFile,
            @Nullable MultipartFile logoFile, UUID primaryCategoryId, List<UUID> additionalCategoryIds,
            List<String> suggestedCategories) {

        var staffAccount = staffAccountRepository.findById(staffAccountId)
            .orElseThrow(() -> new AccountNotFoundException(staffAccountId.toString()));
        if (staffAccount.isLinkedToBusiness()) {
            throw new DomainException("vendor staff account is already linked to a business");
        }

        var rawPassword = RawPassword.of(password);

        var additionalIds = categorySelector.additionalOf(primaryCategoryId, additionalCategoryIds);

        var now = clock.instant();
        var business = Business.registerPendingReview(legalName, displayName, businessPhoneNumber, businessEmail, businessType, now);

        String certificateUrl = storageService.upload(
            business.id().value(), VendorDocumentType.BUSINESS_CERTIFICATE.name(), certificateFile);
        business.attachCertificate(certificateUrl, now);

        if (logoFile != null && !logoFile.isEmpty()) {
            business.attachLogo(
                storageService.upload(business.id().value(), VendorDocumentType.BUSINESS_LOGO.name(), logoFile), now);
        }

        String idFrontUrl = storageService.upload(
            staffAccount.id(), VendorDocumentType.OWNER_ID_FRONT.name(), ownerIdFrontFile);
        String idBackUrl = storageService.upload(
            staffAccount.id(), VendorDocumentType.OWNER_ID_BACK.name(), ownerIdBackFile);
        staffAccount.recordOwnerIdentity(new OwnerIdentity(ownerFullName, ownerIdDocumentType, idFrontUrl, idBackUrl));
        staffAccount.setPasswordHash(passwordEncoder.encode(rawPassword.value()));
        staffAccount.linkToBusiness(business.id());

        business.assignOwner(staffAccount.id(), now);

        businessRepository.save(business);
        staffAccountRepository.save(staffAccount);

        businessRepository.saveCategories(business.id(), primaryCategoryId, additionalIds);

        for (String suggestion : suggestedCategories) {
            categorySuggestionService.submit(CategorySuggestionKind.BUSINESS, suggestion, business.id().value());
        }

        events.publishEvent(new VendorApplicationSubmitted(business.id().value(), displayName, businessEmail.value()));

        var tokenPair = tokenService.issueTokenPair(staffAccount.id(), ActorType.VENDOR_STAFF);
        return new VendorRegistrationResult(business, tokenPair);
    }

}
