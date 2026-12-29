package com.amansi.driveridentity.domain;

import com.amansi.platform.api.DomainException;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DriverProfileTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");
    private static final LocalDate TODAY = LocalDate.of(2024, 1, 1);
    private static final DriverApplicantDetails ADULT = new DriverApplicantDetails(LocalDate.of(1995, 5, 20), null, null);

    @Test
    void startingAProfileIsUnsubmittedAndEmpty() {
        var profile = DriverProfile.startFor(UUID.randomUUID(), NOW);

        assertThat(profile.submitted()).isFalse();
        assertThat(profile.documents().profilePhotoUrl()).isNull();
        assertThat(profile.vehicleDetails()).isNull();
    }

    @Test
    void submittingAnEmptyProfileThrowsListingEverythingMissing() {
        var profile = DriverProfile.startFor(UUID.randomUUID(), NOW);

        assertThatThrownBy(() -> profile.submit(NOW))
            .hasMessageContaining("personal information")
            .hasMessageContaining("profile photo")
            .hasMessageContaining("national ID front photo")
            .hasMessageContaining("emergency contact name")
            .hasMessageContaining("Terms of Service consent")
            .hasMessageContaining("good-standing declaration");
    }

    @Test
    void bicycleDriversAreNotRequiredToSupplyVehicleRegistrationAndCanSubmit() {
        var profile = completeProfileExcept(VehicleType.BICYCLE);

        profile.submit(NOW);

        assertThat(profile.submitted()).isTrue();
        assertThat(profile.submittedAt()).isNotNull();
    }

    @Test
    void carDriversAreRequiredToSupplyVehicleRegistration() {
        var profile = completeProfileExcept(VehicleType.CAR);

        assertThatThrownBy(() -> profile.submit(NOW))
            .hasMessageContaining("vehicle plate number")
            .hasMessageContaining("vehicle color")
            .hasMessageContaining("vehicle registration document");
    }

    @Test
    void submittingAFullyCompletedCarProfileSucceeds() {
        var profile = DriverProfile.startFor(UUID.randomUUID(), NOW);
        attachAllDocumentsExceptVehicleRegistration(profile);
        profile.attachDocument(DocumentType.VEHICLE_REGISTRATION, "in-memory://vehicle_registration/1");
        profile.updatePersonalInfo("Ibrahim", "Traore", "Bamako", "Bamako");
        profile.describeApplicant(ADULT, TODAY);
        profile.updateDetails("NINA1234", VehicleType.CAR, "AB-1234", "Blue");
        profile.updateEmergencyContact("Aminata Diallo", "Sister", "+22373000010", "Bamako, Mali");
        profile.acceptTerms(NOW);
        profile.acceptPrivacy(NOW);
        profile.acceptCodeOfConduct(NOW);
        profile.declareGoodStanding();

        profile.submit(NOW);

        assertThat(profile.submitted()).isTrue();
    }

    @Test
    void commercialPermitAndMarketingPreferencesAreNeverRequiredToSubmit() {
        var profile = DriverProfile.startFor(UUID.randomUUID(), NOW);
        attachAllDocumentsExceptVehicleRegistration(profile);
        profile.updatePersonalInfo("Ibrahim", "Traore", "Bamako", "Bamako");
        profile.describeApplicant(ADULT, TODAY);
        profile.updateDetails("NINA1234", VehicleType.BICYCLE, null, null);
        profile.updateEmergencyContact("Aminata Diallo", "Sister", "+22373000010", null);
        profile.acceptTerms(NOW);
        profile.acceptPrivacy(NOW);
        profile.acceptCodeOfConduct(NOW);
        profile.declareGoodStanding();

        profile.submit(NOW);

        assertThat(profile.documents().commercialPermitUrl()).isNull();
        assertThat(profile.marketingPreferences().sms()).isFalse();
    }

    @Test
    void submittingAlreadySubmittedProfileThrows() {
        var profile = DriverProfile.startFor(UUID.randomUUID(), NOW);
        attachAllDocumentsExceptVehicleRegistration(profile);
        profile.updatePersonalInfo("Ibrahim", "Traore", "Bamako", "Bamako");
        profile.describeApplicant(ADULT, TODAY);
        profile.updateDetails("NINA1234", VehicleType.BICYCLE, null, null);
        profile.updateEmergencyContact("Aminata Diallo", "Sister", "+22373000010", null);
        profile.acceptTerms(NOW);
        profile.acceptPrivacy(NOW);
        profile.acceptCodeOfConduct(NOW);
        profile.declareGoodStanding();
        profile.submit(NOW);

        assertThatThrownBy(() -> profile.submit(NOW)).hasMessageContaining("already been submitted");
    }

    @Test
    void updatingMarketingPreferencesIsIndependentPerChannel() {
        var profile = DriverProfile.startFor(UUID.randomUUID(), NOW);

        profile.updateMarketingPreferences(true, false, true, false, false);

        assertThat(profile.marketingPreferences().sms()).isTrue();
        assertThat(profile.marketingPreferences().call()).isFalse();
        assertThat(profile.marketingPreferences().email()).isTrue();
        assertThat(profile.marketingPreferences().push()).isFalse();
        assertThat(profile.marketingPreferences().chatApps()).isFalse();
    }

    private DriverProfile completeProfileExcept(VehicleType vehicleType) {
        var profile = DriverProfile.startFor(UUID.randomUUID(), NOW);
        attachAllDocumentsExceptVehicleRegistration(profile);
        profile.updatePersonalInfo("Ibrahim", "Traore", "Bamako", "Bamako");
        profile.describeApplicant(ADULT, TODAY);
        profile.updateDetails("NINA1234", vehicleType, null, null);
        profile.updateEmergencyContact("Aminata Diallo", "Sister", "+22373000010", null);
        profile.acceptTerms(NOW);
        profile.acceptPrivacy(NOW);
        profile.acceptCodeOfConduct(NOW);
        profile.declareGoodStanding();
        return profile;
    }

    private void attachAllDocumentsExceptVehicleRegistration(DriverProfile profile) {
        profile.attachDocument(DocumentType.PROFILE_PHOTO, "in-memory://profile_photo/1");
        profile.attachDocument(DocumentType.NATIONAL_ID_FRONT, "in-memory://national_id_front/1");
        profile.attachDocument(DocumentType.NATIONAL_ID_BACK, "in-memory://national_id_back/1");
        profile.attachDocument(DocumentType.LICENSE_FRONT, "in-memory://license_front/1");
    }

    @Test
    void aSubmittedProfileCannotBeEditedWhileItIsUnderReview() {
        var profile = completeProfileExcept(VehicleType.BICYCLE);
        profile.submit(NOW);

        assertThatThrownBy(() -> profile.updatePersonalInfo("A", "B", "Bamako", "Bamako"))
            .isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> profile.attachDocument(DocumentType.PROFILE_PHOTO, "x"))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void reopeningAProfileKeepsItsDataAndLetsTheDriverFixAndSubmitAgain() {
        var profile = completeProfileExcept(VehicleType.BICYCLE);
        profile.submit(NOW);

        profile.reopenForCorrections();

        assertThat(profile.submitted()).isFalse();
        assertThat(profile.documents().profilePhotoUrl()).isNotNull();
        profile.attachDocument(DocumentType.PROFILE_PHOTO, "https://files/new-photo.jpg");
        profile.submit(NOW.plusSeconds(60));
        assertThat(profile.submitted()).isTrue();
        assertThat(profile.documents().profilePhotoUrl()).isEqualTo("https://files/new-photo.jpg");
    }

    @Test
    void aBicycleRiderSubmitsWithoutADrivingLicence() {
        var profile = profileWithoutLicence(VehicleType.BICYCLE);

        profile.submit(NOW);

        assertThat(profile.submitted()).isTrue();
    }

    @Test
    void aMotorcycleRiderCannotSubmitWithoutADrivingLicence() {
        var profile = profileWithoutLicence(VehicleType.MOTORCYCLE);

        assertThatThrownBy(() -> profile.submit(NOW))
            .hasMessageContaining("driving license front photo");
    }

    @Test
    void aMotorcycleRiderSubmitsWithoutARegistrationOrTheBackOfTheLicence() {
        var profile = completeProfileExcept(VehicleType.MOTORCYCLE);
        profile.updateDetails("NINA1234", VehicleType.MOTORCYCLE, "AB-1234", "Blue");

        profile.submit(NOW);

        assertThat(profile.submitted()).isTrue();
    }

    @Test
    void theProvinceIsNoLongerNeeded() {
        var profile = completeProfileExcept(VehicleType.BICYCLE);
        profile.updatePersonalInfo("Ibrahim", "Traore", null, "Bamako");

        profile.submit(NOW);

        assertThat(profile.submitted()).isTrue();
        assertThat(profile.personalInfo().province()).isNull();
    }

    @Test
    void changingContactDetailsWithoutAProvinceKeepsTheOneOnFile() {
        var profile = completeProfileExcept(VehicleType.BICYCLE);
        var contact = new DriverEmergencyContact("Aminata Diallo", "Sister", "+22373000010", null);

        profile.changeContactDetails(null, "Kati", null, contact);

        assertThat(profile.personalInfo().province()).isEqualTo("Bamako");
        assertThat(profile.personalInfo().city()).isEqualTo("Kati");
    }

    @Test
    void theDateOfBirthIsRequiredToSubmit() {
        var profile = DriverProfile.startFor(UUID.randomUUID(), NOW);

        assertThatThrownBy(() -> profile.submit(NOW)).hasMessageContaining("date of birth");
    }

    @Test
    void anUnderAgeApplicantIsRefusedAndNothingIsKept() {
        var profile = DriverProfile.startFor(UUID.randomUUID(), NOW);
        var minor = new DriverApplicantDetails(LocalDate.of(2010, 1, 1), null, null);

        assertThatThrownBy(() -> profile.describeApplicant(minor, TODAY)).isInstanceOf(DomainException.class);
        assertThat(profile.applicantDetails()).isNull();
    }

    private DriverProfile profileWithoutLicence(VehicleType vehicleType) {
        var profile = DriverProfile.startFor(UUID.randomUUID(), NOW);
        profile.attachDocument(DocumentType.PROFILE_PHOTO, "in-memory://profile_photo/1");
        profile.attachDocument(DocumentType.NATIONAL_ID_FRONT, "in-memory://national_id_front/1");
        profile.attachDocument(DocumentType.NATIONAL_ID_BACK, "in-memory://national_id_back/1");
        profile.attachDocument(DocumentType.VEHICLE_REGISTRATION, "in-memory://vehicle_registration/1");
        profile.updatePersonalInfo("Ibrahim", "Traore", "Bamako", "Bamako");
        profile.describeApplicant(ADULT, TODAY);
        profile.updateDetails("NINA1234", vehicleType, "AB-1234", "Blue");
        profile.updateEmergencyContact("Aminata Diallo", "Sister", "+22373000010", null);
        profile.acceptTerms(NOW);
        profile.acceptPrivacy(NOW);
        profile.acceptCodeOfConduct(NOW);
        profile.declareGoodStanding();
        return profile;
    }
}
