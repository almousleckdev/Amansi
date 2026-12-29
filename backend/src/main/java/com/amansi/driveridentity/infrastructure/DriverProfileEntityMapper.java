package com.amansi.driveridentity.infrastructure;

import com.amansi.driveridentity.domain.DriverApplicantDetails;
import com.amansi.driveridentity.domain.DriverEmergencyContact;
import com.amansi.driveridentity.domain.DriverIdentityDocuments;
import com.amansi.driveridentity.domain.DriverLegalConsents;
import com.amansi.driveridentity.domain.DriverMarketingPreferences;
import com.amansi.driveridentity.domain.DriverPersonalInfo;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverSubmissionState;
import com.amansi.driveridentity.domain.DriverVehicleDetails;
import com.amansi.driveridentity.domain.Gender;
import com.amansi.driveridentity.domain.VehicleType;
import com.amansi.driveridentity.domain.WorkType;
import org.jspecify.annotations.Nullable;

final class DriverProfileEntityMapper {

    private DriverProfileEntityMapper() {
    }

    static DriverProfile toDomain(DriverProfileJpaEntity entity) {
        return DriverProfile.reconstitute(
            entity.getId(),
            entity.getDriverAccountId(),
            entity.getCreatedAt(),
            toPersonalInfo(entity),
            toApplicantDetails(entity),
            toVehicleDetails(entity),
            toDocuments(entity),
            toEmergencyContact(entity),
            new DriverMarketingPreferences(
                entity.isMarketingSmsConsent(), entity.isMarketingCallConsent(), entity.isMarketingEmailConsent(),
                entity.isMarketingPushConsent(), entity.isMarketingChatAppsConsent()),
            new DriverLegalConsents(
                entity.getAcceptedTermsAt(), entity.getAcceptedPrivacyAt(), entity.getAcceptedCodeOfConductAt(),
                entity.isDeclaredGoodStanding()),
            new DriverSubmissionState(entity.isSubmitted(), entity.getSubmittedAt()));
    }

    static void applyTo(DriverProfileJpaEntity entity, DriverProfile profile) {
        entity.setId(profile.id());
        entity.setDriverAccountId(profile.driverAccountId());
        entity.setCreatedAt(profile.createdAt());

        var personalInfo = profile.personalInfo();
        entity.setFirstName(personalInfo != null ? personalInfo.firstName() : null);
        entity.setLastName(personalInfo != null ? personalInfo.lastName() : null);
        entity.setProvince(personalInfo != null ? personalInfo.province() : null);
        entity.setCity(personalInfo != null ? personalInfo.city() : null);

        var applicant = profile.applicantDetails();
        entity.setDateOfBirth(applicant != null ? applicant.dateOfBirth() : null);
        entity.setWorkType(applicant != null && applicant.workType() != null ? applicant.workType().name() : null);
        entity.setGender(applicant != null && applicant.gender() != null ? applicant.gender().name() : null);

        var vehicle = profile.vehicleDetails();
        entity.setVehicleType(vehicle != null ? vehicle.vehicleType().name() : null);
        entity.setVehiclePlateNumber(vehicle != null ? vehicle.plateNumber() : null);
        entity.setVehicleColor(vehicle != null ? vehicle.color() : null);

        var documents = profile.documents();
        entity.setNationalIdNumber(documents.nationalIdNumber());
        entity.setProfilePhotoUrl(documents.profilePhotoUrl());
        entity.setNationalIdFrontUrl(documents.nationalIdFrontUrl());
        entity.setNationalIdBackUrl(documents.nationalIdBackUrl());
        entity.setDrivingLicenseFrontUrl(documents.drivingLicenseFrontUrl());
        entity.setDrivingLicenseBackUrl(documents.drivingLicenseBackUrl());
        entity.setVehicleRegistrationUrl(documents.vehicleRegistrationUrl());
        entity.setCommercialPermitUrl(documents.commercialPermitUrl());
        entity.setInsuranceUrl(documents.insuranceUrl());
        entity.setHealthCertificateUrl(documents.healthCertificateUrl());

        var emergencyContact = profile.emergencyContact();
        entity.setEmergencyContactName(emergencyContact != null ? emergencyContact.name() : null);
        entity.setEmergencyContactRelationship(emergencyContact != null ? emergencyContact.relationship() : null);
        entity.setEmergencyContactPhone(emergencyContact != null ? emergencyContact.phone() : null);
        entity.setEmergencyContactAddress(emergencyContact != null ? emergencyContact.address() : null);

        var marketingPreferences = profile.marketingPreferences();
        entity.setMarketingSmsConsent(marketingPreferences.sms());
        entity.setMarketingCallConsent(marketingPreferences.call());
        entity.setMarketingEmailConsent(marketingPreferences.email());
        entity.setMarketingPushConsent(marketingPreferences.push());
        entity.setMarketingChatAppsConsent(marketingPreferences.chatApps());

        var legalConsents = profile.legalConsents();
        entity.setAcceptedTermsAt(legalConsents.acceptedTermsAt());
        entity.setAcceptedPrivacyAt(legalConsents.acceptedPrivacyAt());
        entity.setAcceptedCodeOfConductAt(legalConsents.acceptedCodeOfConductAt());
        entity.setDeclaredGoodStanding(legalConsents.declaredGoodStanding());

        var submissionState = profile.submissionState();
        entity.setSubmitted(submissionState.submitted());
        entity.setSubmittedAt(submissionState.submittedAt());
    }

    private static @Nullable DriverPersonalInfo toPersonalInfo(DriverProfileJpaEntity entity) {
        if (entity.getFirstName() == null) {
            return null;
        }
        return new DriverPersonalInfo(entity.getFirstName(), entity.getLastName(), entity.getProvince(), entity.getCity());
    }

    private static @Nullable DriverApplicantDetails toApplicantDetails(DriverProfileJpaEntity entity) {
        if (entity.getDateOfBirth() == null) {
            return null;
        }
        return new DriverApplicantDetails(
            entity.getDateOfBirth(),
            entity.getWorkType() == null ? null : WorkType.valueOf(entity.getWorkType()),
            entity.getGender() == null ? null : Gender.valueOf(entity.getGender()));
    }

    private static @Nullable DriverVehicleDetails toVehicleDetails(DriverProfileJpaEntity entity) {
        if (entity.getVehicleType() == null) {
            return null;
        }
        return new DriverVehicleDetails(
            VehicleType.valueOf(entity.getVehicleType()), entity.getVehiclePlateNumber(), entity.getVehicleColor());
    }

    private static DriverIdentityDocuments toDocuments(DriverProfileJpaEntity entity) {
        return new DriverIdentityDocuments(
            entity.getNationalIdNumber(), entity.getProfilePhotoUrl(), entity.getNationalIdFrontUrl(),
            entity.getNationalIdBackUrl(), entity.getDrivingLicenseFrontUrl(), entity.getDrivingLicenseBackUrl(),
            entity.getVehicleRegistrationUrl(), entity.getCommercialPermitUrl(), entity.getInsuranceUrl(),
            entity.getHealthCertificateUrl());
    }

    private static @Nullable DriverEmergencyContact toEmergencyContact(DriverProfileJpaEntity entity) {
        if (entity.getEmergencyContactName() == null) {
            return null;
        }
        return new DriverEmergencyContact(
            entity.getEmergencyContactName(), entity.getEmergencyContactRelationship(),
            entity.getEmergencyContactPhone(), entity.getEmergencyContactAddress());
    }
}
