package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.sharedkernel.BusinessType;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class BusinessAdminService {

    private final BusinessRepository repository;
    private final Clock clock;

    public BusinessAdminService(BusinessRepository repository, Clock clock) {
        this.repository = repository;
        this.clock = clock;
    }

    public Business registerPendingReview(
            String legalName, String displayName, PhoneNumber businessPhoneNumber, Email businessEmail,
            BusinessType businessType) {
        var business = Business.registerPendingReview(
            legalName, displayName, businessPhoneNumber, businessEmail, businessType, clock.instant());
        repository.save(business);
        return business;
    }

    public void approve(TenantId businessId) {
        var business = findOrThrow(businessId);
        business.approve(clock.instant());
        repository.save(business);
    }

    public void reject(TenantId businessId, String reason) {
        reject(businessId, reason, true);
    }

    public void reject(TenantId businessId, String reason, boolean allowResubmission) {
        var business = findOrThrow(businessId);
        business.reject(reason, allowResubmission, clock.instant());
        repository.save(business);
    }

    public void suspend(TenantId businessId, String reason) {
        var business = findOrThrow(businessId);
        business.suspend(reason, clock.instant());
        repository.save(business);
    }

    public void reactivate(TenantId businessId) {
        var business = findOrThrow(businessId);
        business.reactivate(clock.instant());
        repository.save(business);
    }

    public void deactivate(TenantId businessId, String reason) {
        var business = findOrThrow(businessId);
        business.deactivate(reason, clock.instant());
        repository.save(business);
    }

    public void delete(TenantId businessId, String reason) {
        var business = findOrThrow(businessId);
        business.delete(reason, clock.instant());
        repository.save(business);
    }

    public void assignOwner(TenantId businessId, UUID staffAccountId) {
        var business = findOrThrow(businessId);
        business.assignOwner(staffAccountId, clock.instant());
        repository.save(business);
    }

    @Transactional
    @TenantScoped
    public Business getCurrentBusiness() {
        var businessId = TenantContext.current().orElseThrow(MissingTenantContextException::new);
        return findOrThrow(businessId);
    }

    private Business findOrThrow(TenantId businessId) {
        return repository.findById(businessId)
            .orElseThrow(() -> new ResourceNotFoundException("business not found: " + businessId.value()));
    }
}
