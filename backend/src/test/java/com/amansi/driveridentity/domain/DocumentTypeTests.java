package com.amansi.driveridentity.domain;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class DocumentTypeTests {

    @Test
    void identityAndLegalDocumentsAreSensitive() {
        assertThat(DocumentType.NATIONAL_ID_FRONT.sensitive()).isTrue();
        assertThat(DocumentType.NATIONAL_ID_BACK.sensitive()).isTrue();
        assertThat(DocumentType.LICENSE_FRONT.sensitive()).isTrue();
        assertThat(DocumentType.LICENSE_BACK.sensitive()).isTrue();
        assertThat(DocumentType.VEHICLE_REGISTRATION.sensitive()).isTrue();
        assertThat(DocumentType.COMMERCIAL_PERMIT.sensitive()).isTrue();
        assertThat(DocumentType.INSURANCE.sensitive()).isTrue();
    }

    @Test
    void theProfilePhotoIsNotSensitive() {
        assertThat(DocumentType.PROFILE_PHOTO.sensitive()).isFalse();
    }
}
