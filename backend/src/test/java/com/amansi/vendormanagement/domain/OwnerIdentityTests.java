package com.amansi.vendormanagement.domain;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OwnerIdentityTests {

    @Test
    void rejectsABlankFullName() {
        assertThatThrownBy(() -> new OwnerIdentity(" ", IdDocumentType.PASSPORT, "front-url", "back-url"))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void rejectsAMissingIdFrontUrl() {
        assertThatThrownBy(() -> new OwnerIdentity("Ibrahim Traore", IdDocumentType.PASSPORT, null, "back-url"))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void rejectsAMissingIdBackUrl() {
        assertThatThrownBy(() -> new OwnerIdentity("Ibrahim Traore", IdDocumentType.PASSPORT, "front-url", null))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
