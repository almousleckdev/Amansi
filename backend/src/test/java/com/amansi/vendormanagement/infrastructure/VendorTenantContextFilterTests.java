package com.amansi.vendormanagement.infrastructure;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.AllLocations;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockFilterChain;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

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
        var repository = new VendorStaffAccountAuthRepository() {
            @Override
            public Optional<VendorStaffAccount> findById(UUID id) {
                return Optional.of(account);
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
        new VendorTenantContextFilter(repository).doFilter(request, response, new MockFilterChain());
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

    @Test
    void anAccountWithoutAPendingPasswordChangeIsNotBlocked() throws Exception {
        var account = accountWithTemporaryPassword();
        account.setPasswordHash("own-hash");

        assertThat(run(account, "GET", "/api/v1/vendor/catalog/products").getStatus()).isEqualTo(200);
    }
}
