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
        assertThat(DocumentType.HEALTH_CERTIFICATE.sensitive()).isTrue();
    }

    @Test
    void aBicycleNeedsNeitherALicenceNorARegistration() {
        assertThat(DocumentType.LICENSE_FRONT.requiredFor(VehicleType.BICYCLE)).isFalse();
        assertThat(DocumentType.LICENSE_BACK.requiredFor(VehicleType.BICYCLE)).isFalse();
        assertThat(DocumentType.VEHICLE_REGISTRATION.requiredFor(VehicleType.BICYCLE)).isFalse();
        assertThat(DocumentType.NATIONAL_ID_FRONT.requiredFor(VehicleType.BICYCLE)).isTrue();
    }

    @Test
    void motorVehiclesNeedALicenceButNeverItsBack() {
        for (var vehicle : new VehicleType[] {VehicleType.MOTORCYCLE, VehicleType.CAR}) {
            assertThat(DocumentType.LICENSE_FRONT.requiredFor(vehicle)).isTrue();
            assertThat(DocumentType.LICENSE_BACK.requiredFor(vehicle)).isFalse();
        }
    }

    @Test
    void onlyACarNeedsARegistration() {
        assertThat(DocumentType.VEHICLE_REGISTRATION.requiredFor(VehicleType.CAR)).isTrue();
        assertThat(DocumentType.VEHICLE_REGISTRATION.requiredFor(VehicleType.MOTORCYCLE)).isFalse();
    }

    @Test
    void theHealthCertificateIsNeverRequired() {
        for (var vehicle : VehicleType.values()) {
            assertThat(DocumentType.HEALTH_CERTIFICATE.requiredFor(vehicle)).isFalse();
        }
    }

    @Test
    void theProfilePhotoIsNotSensitive() {
        assertThat(DocumentType.PROFILE_PHOTO.sensitive()).isFalse();
    }
}
