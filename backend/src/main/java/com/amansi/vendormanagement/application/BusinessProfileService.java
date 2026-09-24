package com.amansi.vendormanagement.application;

import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.VendorDocumentType;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.util.Set;

@Service
public class BusinessProfileService {

    private static final Set<String> ACCEPTED_LOGO_TYPES = Set.of("image/jpeg", "image/png", "image/webp");

    private final BusinessRepository businessRepository;
    private final DocumentStorageService storageService;
    private final Clock clock;

    public BusinessProfileService(BusinessRepository businessRepository, DocumentStorageService storageService, Clock clock) {
        this.businessRepository = businessRepository;
        this.storageService = storageService;
        this.clock = clock;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROFILE_UPDATE)
    public Business updateProfile(
            String displayName, @Nullable String description, PhoneNumber businessPhoneNumber, Email businessEmail) {
        var business = currentBusiness();
        business.updateProfile(displayName, description, businessPhoneNumber, businessEmail, clock.instant());
        businessRepository.save(business);
        return business;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROFILE_UPDATE)
    public Business replaceLogo(MultipartFile file) {
        if (file.isEmpty() || file.getContentType() == null || !ACCEPTED_LOGO_TYPES.contains(file.getContentType())) {
            throw new DomainException("the logo must be a JPG, PNG or WebP image");
        }
        var business = currentBusiness();
        business.attachLogo(storageService.upload(business.id().value(), VendorDocumentType.BUSINESS_LOGO.name(), file), clock.instant());
        businessRepository.save(business);
        return business;
    }

    private Business currentBusiness() {
        var businessId = TenantContext.current().orElseThrow(MissingTenantContextException::new);
        return businessRepository.findById(businessId)
            .orElseThrow(() -> new ResourceNotFoundException("business not found: " + businessId.value()));
    }
}
