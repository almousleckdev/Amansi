package com.amansi.vendormanagement.application;

import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.BusinessVertical;
import com.amansi.vendormanagement.domain.CategorySuggestionRepository;
import com.amansi.vendormanagement.domain.IdDocumentType;
import com.amansi.vendormanagement.domain.OwnerIdentity;
import com.amansi.vendormanagement.domain.VendorDocumentType;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@Service
public class VendorRegistrationService {

    private final VendorStaffAccountAuthRepository staffAccountRepository;
    private final BusinessRepository businessRepository;
    private final CategorySuggestionRepository categorySuggestionRepository;
    private final DocumentStorageService storageService;
    private final Clock clock;

    public VendorRegistrationService(
            VendorStaffAccountAuthRepository staffAccountRepository, BusinessRepository businessRepository,
            CategorySuggestionRepository categorySuggestionRepository, DocumentStorageService storageService,
            Clock clock) {
        this.staffAccountRepository = staffAccountRepository;
        this.businessRepository = businessRepository;
        this.categorySuggestionRepository = categorySuggestionRepository;
        this.storageService = storageService;
        this.clock = clock;
    }

    @Transactional
    public Business submitRegistration(
            UUID staffAccountId, String legalName, String displayName, PhoneNumber businessPhoneNumber,
            Email businessEmail, BusinessVertical vertical, MultipartFile certificateFile,
            String ownerFullName, IdDocumentType ownerIdDocumentType,
            MultipartFile ownerIdFrontFile, MultipartFile ownerIdBackFile,
            List<String> suggestedCategories) {

        var staffAccount = staffAccountRepository.findById(staffAccountId)
            .orElseThrow(() -> new AccountNotFoundException(staffAccountId.toString()));
        if (staffAccount.isLinkedToBusiness()) {
            throw new DomainException("vendor staff account is already linked to a business");
        }

        var now = clock.instant();
        var business = Business.registerPendingReview(legalName, displayName, businessPhoneNumber, businessEmail, vertical, now);

        String certificateUrl = storageService.upload(
            business.id().value(), VendorDocumentType.BUSINESS_CERTIFICATE.name(), certificateFile);
        business.attachCertificate(certificateUrl, now);

        String idFrontUrl = storageService.upload(
            staffAccount.id(), VendorDocumentType.OWNER_ID_FRONT.name(), ownerIdFrontFile);
        String idBackUrl = storageService.upload(
            staffAccount.id(), VendorDocumentType.OWNER_ID_BACK.name(), ownerIdBackFile);
        staffAccount.recordOwnerIdentity(new OwnerIdentity(ownerFullName, ownerIdDocumentType, idFrontUrl, idBackUrl));
        staffAccount.linkToBusiness(business.id());

        business.assignOwner(staffAccount.id(), now);

        businessRepository.save(business);
        staffAccountRepository.save(staffAccount);

        for (String suggestion : suggestedCategories) {
            categorySuggestionRepository.save(business.id(), suggestion, now);
        }

        return business;
    }
}
