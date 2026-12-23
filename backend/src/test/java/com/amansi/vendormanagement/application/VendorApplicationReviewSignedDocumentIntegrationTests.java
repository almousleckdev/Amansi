package com.amansi.vendormanagement.application;

import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.IdDocumentType;
import com.amansi.vendormanagement.domain.OwnerIdentity;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class VendorApplicationReviewSignedDocumentIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired VendorApplicationReviewService reviewService;
    @Autowired BusinessRepository businesses;
    @Autowired VendorStaffAccountAuthRepository staffAccounts;

    @AfterEach
    void cleanUp() {
        AdminActorContext.clear();
    }

    @Test
    void theCertificateAndOwnerIdAreServedAsShortLivedSignedUrlsNotTheirStoredReference() {
        var now = Instant.now();
        var business = Business.registerPendingReview(
            "Naddina SARL", "Naddina Grill", PhoneNumber.of("+22370002222"), Email.of("owner@signed-doc.ml"),
            BusinessType.RESTAURANT, now);
        var certificateReference = "cld-auth:image:jpg:amansi/vendor/" + business.id().value() + "/BUSINESS_CERTIFICATE_1";
        business.attachCertificate(certificateReference, now);

        var account = VendorStaffAccount.registerViaPhone(PhoneNumber.of("+22370003333"), now);
        var idFrontReference = "cld-auth:image:jpg:amansi/vendor/" + account.id() + "/OWNER_ID_FRONT_1";
        account.recordOwnerIdentity(new OwnerIdentity("Ibrahim Traore", IdDocumentType.PASSPORT, idFrontReference, "https://files/id-back.jpg"));
        account.linkToBusiness(business.id());
        business.assignOwner(account.id(), now);

        businesses.save(business);
        staffAccounts.save(account);

        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_READ)));
        var detail = reviewService.detail(business.id().value());

        assertThat(detail.certificateDocumentUrl()).isNotEqualTo(certificateReference);
        assertThat(detail.certificateDocumentUrl()).startsWith("https://api.cloudinary.com/");
        assertThat(detail.certificateDocumentUrl()).contains("expires_at=").contains("signature=");
        assertThat(detail.owner().idFrontUrl()).isNotEqualTo(idFrontReference);
        assertThat(detail.owner().idFrontUrl()).startsWith("https://api.cloudinary.com/");
        assertThat(detail.owner().idBackUrl()).isEqualTo("https://files/id-back.jpg");
    }
}
