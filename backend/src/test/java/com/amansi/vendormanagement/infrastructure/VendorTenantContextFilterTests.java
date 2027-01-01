package com.amansi.vendormanagement.infrastructure;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.application.CashPolicyService;
import com.amansi.vendormanagement.domain.AllLocations;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.Email;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockFilterChain;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;

class VendorTenantContextFilterTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");

    @AfterEach
    void cleanUp() {
        AuthenticatedActorContext.clear();
    }

    private VendorStaffAccount accountWithTemporaryPassword() {
        var account = VendorStaffAccount.create(
            TenantId.generate(), PhoneNumber.of("+22370000200"), VendorStaffRole.STAFF, new AllLocations(), NOW);
        account.assignTemporaryPassword("hash");
        return account;
    }

    private MockHttpServletResponse run(VendorStaffAccount account, String method, String path) throws Exception {
        return run(account, method, path, BusinessStatus.ACTIVE);
    }

    private MockHttpServletResponse run(
            VendorStaffAccount account, String method, String path, BusinessStatus status) throws Exception {
        var repository = new VendorStaffAccountAuthRepository() {
            @Override
            public Optional<VendorStaffAccount> findById(UUID id) {
                return Optional.of(account);
            }

            @Override
            public Optional<VendorStaffAccount> findByIdForUpdate(UUID id) {
                return findById(id);
            }

            @Override
            public Optional<VendorStaffAccount> findByPhoneNumber(PhoneNumber phoneNumber) {
                return Optional.empty();
            }

            @Override
            public void save(VendorStaffAccount toSave) {
            }
        };
        AuthenticatedActorContext.set(new AuthenticatedToken(account.id(), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS));
        var request = new MockHttpServletRequest(method, path);
        var response = new MockHttpServletResponse();
        var businesses = businessesWithStatus(status);
        new VendorTenantContextFilter(repository, businesses, mock(CashPolicyService.class)).doFilter(request, response, new MockFilterChain());
        return response;
    }

    @Test
    void aPendingPasswordChangeBlocksEveryVendorEndpointExceptTheSelfProfileAndPasswordChange() throws Exception {
        var account = accountWithTemporaryPassword();

        var blocked = run(account, "GET", "/api/v1/vendor/catalog/products");
        assertThat(blocked.getStatus()).isEqualTo(403);
        assertThat(blocked.getContentAsString()).contains("PASSWORD_CHANGE_REQUIRED");

        assertThat(run(account, "GET", "/api/v1/vendor/staff/me").getStatus()).isEqualTo(200);
        assertThat(run(account, "POST", "/api/v1/vendor/staff/me/password").getStatus()).isEqualTo(200);
        assertThat(run(account, "POST", "/api/v1/vendor/auth/refresh").getStatus()).isEqualTo(200);
    }

    private BusinessRepository businessesWithStatus(BusinessStatus status) {
        return new BusinessRepository() {
            @Override
            public Optional<Business> findById(TenantId id) {
                return Optional.of(Business.reconstitute(
                    id, "Legal", "Display", PhoneNumber.of("+22370000300"), Email.of("owner@example.ml"), status,
                    BusinessType.RESTAURANT, null, null, null, null, null, null, null, true, 0, NOW, NOW, null));
            }

            @Override
            public List<Business> findAll() {
                return List.of();
            }

            @Override
            public void save(Business business) {
            }

            @Override
            public void saveCategories(TenantId businessId, UUID primaryCategoryId, List<UUID> additionalCategoryIds) {
            }

            @Override
            public List<UUID> findCategoryIds(TenantId businessId) {
                return List.of();
            }
        };
    }

    private VendorStaffAccount activeAccount() {
        var account = accountWithTemporaryPassword();
        account.setPasswordHash("own-hash");
        return account;
    }

    @Test
    void anActiveBusinessMayUseEveryVendorEndpoint() throws Exception {
        assertThat(run(activeAccount(), "GET", "/api/v1/vendor/catalog/products", BusinessStatus.ACTIVE).getStatus()).isEqualTo(200);
    }

    @Test
    void everyNonActiveBusinessIsBlockedFromTenantEndpointsWithADistinctErrorCode() throws Exception {
        for (var status : List.of(BusinessStatus.PENDING_REVIEW, BusinessStatus.REJECTED, BusinessStatus.SUSPENDED,
                BusinessStatus.DEACTIVATED, BusinessStatus.DELETED)) {
            var blocked = run(activeAccount(), "GET", "/api/v1/vendor/catalog/products", status);

            assertThat(blocked.getStatus()).as(status.name()).isEqualTo(403);
            assertThat(blocked.getContentAsString()).contains("\"code\":\"BUSINESS_" + status.name() + "\"");
            assertThat(run(activeAccount(), "PUT", "/api/v1/vendor/profile", status).getStatus()).as(status.name()).isEqualTo(403);
            assertThat(run(activeAccount(), "POST", "/api/v1/vendor/staff", status).getStatus()).as(status.name()).isEqualTo(403);
        }
    }

    @Test
    void anyStatusMayStillReadItsOwnProfileAndUseTheAuthEndpoints() throws Exception {
        for (var status : BusinessStatus.values()) {
            assertThat(run(activeAccount(), "GET", "/api/v1/vendor/staff/me", status).getStatus()).as(status.name()).isEqualTo(200);
            assertThat(run(activeAccount(), "POST", "/api/v1/vendor/auth/refresh", status).getStatus()).as(status.name()).isEqualTo(200);
        }
    }

    @Test
    void onlyAPendingBusinessMayStillCreateItsFirstLocation() throws Exception {
        assertThat(run(activeAccount(), "POST", "/api/v1/vendor/locations", BusinessStatus.PENDING_REVIEW).getStatus()).isEqualTo(200);
        for (var status : List.of(BusinessStatus.REJECTED, BusinessStatus.SUSPENDED, BusinessStatus.DEACTIVATED, BusinessStatus.DELETED)) {
            assertThat(run(activeAccount(), "POST", "/api/v1/vendor/locations", status).getStatus()).as(status.name()).isEqualTo(403);
        }
    }

    @Test
    void aPendingBusinessMayCheckWhetherItsFirstLocationWasSavedButNotChangeIt() throws Exception {
        assertThat(run(activeAccount(), "GET", "/api/v1/vendor/locations", BusinessStatus.PENDING_REVIEW).getStatus()).isEqualTo(200);
        assertThat(run(activeAccount(), "PUT", "/api/v1/vendor/locations", BusinessStatus.PENDING_REVIEW).getStatus()).isEqualTo(403);
        assertThat(run(activeAccount(), "GET", "/api/v1/vendor/locations/1", BusinessStatus.PENDING_REVIEW).getStatus()).isEqualTo(403);
    }

    @Test
    void anyStatusMayRegisterAndForgetItsPhoneSoThatADecisionReachesIt() throws Exception {
        for (var status : BusinessStatus.values()) {
            assertThat(run(activeAccount(), "PUT", "/api/v1/vendor/devices/push-token", status).getStatus()).as(status.name()).isEqualTo(200);
            assertThat(run(activeAccount(), "DELETE", "/api/v1/vendor/devices/push-token", status).getStatus()).as(status.name()).isEqualTo(200);
        }
    }

    @Test
    void aRejectedBusinessMayOnlyReadAndCorrectItsApplication() throws Exception {
        assertThat(run(activeAccount(), "GET", "/api/v1/vendor/application", BusinessStatus.REJECTED).getStatus()).isEqualTo(200);
        assertThat(run(activeAccount(), "PUT", "/api/v1/vendor/application", BusinessStatus.REJECTED).getStatus()).isEqualTo(200);
        assertThat(run(activeAccount(), "POST", "/api/v1/vendor/application", BusinessStatus.REJECTED).getStatus()).isEqualTo(403);
        assertThat(run(activeAccount(), "GET", "/api/v1/vendor/locations", BusinessStatus.REJECTED).getStatus()).isEqualTo(403);
    }

    @Test
    void onlyARejectedBusinessMayReachTheApplicationEndpoint() throws Exception {
        for (var status : List.of(BusinessStatus.PENDING_REVIEW, BusinessStatus.SUSPENDED, BusinessStatus.DEACTIVATED, BusinessStatus.DELETED)) {
            assertThat(run(activeAccount(), "PUT", "/api/v1/vendor/application", status).getStatus()).as(status.name()).isEqualTo(403);
        }
    }

    @Test
    void anAccountWithoutAPendingPasswordChangeIsNotBlocked() throws Exception {
        var account = accountWithTemporaryPassword();
        account.setPasswordHash("own-hash");

        assertThat(run(account, "GET", "/api/v1/vendor/catalog/products").getStatus()).isEqualTo(200);
    }
}
