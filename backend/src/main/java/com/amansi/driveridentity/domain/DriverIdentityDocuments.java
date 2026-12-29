package com.amansi.driveridentity.domain;

import org.jspecify.annotations.Nullable;

public record DriverIdentityDocuments(
    @Nullable String nationalIdNumber,
    @Nullable String profilePhotoUrl,
    @Nullable String nationalIdFrontUrl,
    @Nullable String nationalIdBackUrl,
    @Nullable String drivingLicenseFrontUrl,
    @Nullable String drivingLicenseBackUrl,
    @Nullable String vehicleRegistrationUrl,
    @Nullable String commercialPermitUrl,
    @Nullable String insuranceUrl,
    @Nullable String healthCertificateUrl) {

    public static DriverIdentityDocuments empty() {
        return new DriverIdentityDocuments(null, null, null, null, null, null, null, null, null, null);
    }

    public DriverIdentityDocuments withNationalIdNumber(String nationalIdNumber) {
        return new DriverIdentityDocuments(nationalIdNumber, profilePhotoUrl, nationalIdFrontUrl, nationalIdBackUrl,
            drivingLicenseFrontUrl, drivingLicenseBackUrl, vehicleRegistrationUrl, commercialPermitUrl, insuranceUrl, healthCertificateUrl);
    }

    public DriverIdentityDocuments withDocument(DocumentType type, String url) {
        return switch (type) {
            case PROFILE_PHOTO -> new DriverIdentityDocuments(nationalIdNumber, url, nationalIdFrontUrl,
                nationalIdBackUrl, drivingLicenseFrontUrl, drivingLicenseBackUrl, vehicleRegistrationUrl,
                commercialPermitUrl, insuranceUrl, healthCertificateUrl);
            case NATIONAL_ID_FRONT -> new DriverIdentityDocuments(nationalIdNumber, profilePhotoUrl, url,
                nationalIdBackUrl, drivingLicenseFrontUrl, drivingLicenseBackUrl, vehicleRegistrationUrl,
                commercialPermitUrl, insuranceUrl, healthCertificateUrl);
            case NATIONAL_ID_BACK -> new DriverIdentityDocuments(nationalIdNumber, profilePhotoUrl,
                nationalIdFrontUrl, url, drivingLicenseFrontUrl, drivingLicenseBackUrl, vehicleRegistrationUrl,
                commercialPermitUrl, insuranceUrl, healthCertificateUrl);
            case LICENSE_FRONT -> new DriverIdentityDocuments(nationalIdNumber, profilePhotoUrl, nationalIdFrontUrl,
                nationalIdBackUrl, url, drivingLicenseBackUrl, vehicleRegistrationUrl, commercialPermitUrl,
                insuranceUrl, healthCertificateUrl);
            case LICENSE_BACK -> new DriverIdentityDocuments(nationalIdNumber, profilePhotoUrl, nationalIdFrontUrl,
                nationalIdBackUrl, drivingLicenseFrontUrl, url, vehicleRegistrationUrl, commercialPermitUrl,
                insuranceUrl, healthCertificateUrl);
            case VEHICLE_REGISTRATION -> new DriverIdentityDocuments(nationalIdNumber, profilePhotoUrl,
                nationalIdFrontUrl, nationalIdBackUrl, drivingLicenseFrontUrl, drivingLicenseBackUrl, url,
                commercialPermitUrl, insuranceUrl, healthCertificateUrl);
            case COMMERCIAL_PERMIT -> new DriverIdentityDocuments(nationalIdNumber, profilePhotoUrl,
                nationalIdFrontUrl, nationalIdBackUrl, drivingLicenseFrontUrl, drivingLicenseBackUrl,
                vehicleRegistrationUrl, url, insuranceUrl, healthCertificateUrl);
            case INSURANCE -> new DriverIdentityDocuments(nationalIdNumber, profilePhotoUrl, nationalIdFrontUrl,
                nationalIdBackUrl, drivingLicenseFrontUrl, drivingLicenseBackUrl, vehicleRegistrationUrl,
                commercialPermitUrl, url, healthCertificateUrl);
            case HEALTH_CERTIFICATE -> new DriverIdentityDocuments(nationalIdNumber, profilePhotoUrl,
                nationalIdFrontUrl, nationalIdBackUrl, drivingLicenseFrontUrl, drivingLicenseBackUrl,
                vehicleRegistrationUrl, commercialPermitUrl, insuranceUrl, url);
        };
    }

    public @Nullable String urlOf(DocumentType type) {
        return switch (type) {
            case PROFILE_PHOTO -> profilePhotoUrl;
            case NATIONAL_ID_FRONT -> nationalIdFrontUrl;
            case NATIONAL_ID_BACK -> nationalIdBackUrl;
            case LICENSE_FRONT -> drivingLicenseFrontUrl;
            case LICENSE_BACK -> drivingLicenseBackUrl;
            case VEHICLE_REGISTRATION -> vehicleRegistrationUrl;
            case COMMERCIAL_PERMIT -> commercialPermitUrl;
            case INSURANCE -> insuranceUrl;
            case HEALTH_CERTIFICATE -> healthCertificateUrl;
        };
    }
}
