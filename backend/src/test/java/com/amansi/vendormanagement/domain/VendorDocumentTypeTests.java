package com.amansi.vendormanagement.domain;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class VendorDocumentTypeTests {

    @Test
    void theCertificateAndOwnerIdDocumentsAreSensitive() {
        assertThat(VendorDocumentType.BUSINESS_CERTIFICATE.sensitive()).isTrue();
        assertThat(VendorDocumentType.OWNER_ID_FRONT.sensitive()).isTrue();
        assertThat(VendorDocumentType.OWNER_ID_BACK.sensitive()).isTrue();
    }

    @Test
    void theLogoAndCoverImageAreNotSensitive() {
        assertThat(VendorDocumentType.BUSINESS_LOGO.sensitive()).isFalse();
        assertThat(VendorDocumentType.BUSINESS_COVER_IMAGE.sensitive()).isFalse();
    }
}
