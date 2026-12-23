package com.amansi.identityinfrastructure.infrastructure;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class CloudinaryAuthenticatedReferenceTests {

    @Test
    void encodingAndParsingRoundTripsEveryField() {
        var reference = CloudinaryAuthenticatedReference.of("image", "jpg", "amansi/driver/owner-1/NATIONAL_ID_FRONT_123");

        var parsed = CloudinaryAuthenticatedReference.parse(reference.encode());

        assertThat(parsed.resourceType()).isEqualTo("image");
        assertThat(parsed.format()).isEqualTo("jpg");
        assertThat(parsed.publicId()).isEqualTo("amansi/driver/owner-1/NATIONAL_ID_FRONT_123");
    }

    @Test
    void recognizesItsOwnEncodingAndNothingElse() {
        var reference = CloudinaryAuthenticatedReference.of("image", "jpg", "amansi/driver/owner-1/NATIONAL_ID_FRONT_123");

        assertThat(CloudinaryAuthenticatedReference.isReference(reference.encode())).isTrue();
        assertThat(CloudinaryAuthenticatedReference.isReference("https://res.cloudinary.com/x/image/upload/v1/a.jpg")).isFalse();
        assertThat(CloudinaryAuthenticatedReference.isReference(null)).isFalse();
    }
}
