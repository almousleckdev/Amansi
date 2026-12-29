package com.amansi.driveridentity.domain;

import com.amansi.platform.api.DomainException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class DriverProfile {

    private final UUID id;
    private final UUID driverAccountId;
    private final Instant createdAt;

    private @Nullable DriverPersonalInfo personalInfo;
    private @Nullable DriverApplicantDetails applicantDetails;
    private @Nullable DriverVehicleDetails vehicleDetails;
    private DriverIdentityDocuments documents;
    private @Nullable DriverEmergencyContact emergencyContact;
    private DriverMarketingPreferences marketingPreferences;
    private DriverLegalConsents legalConsents;
    private DriverSubmissionState submissionState;

    private DriverProfile(
            UUID id, UUID driverAccountId, Instant createdAt,
            @Nullable DriverPersonalInfo personalInfo, @Nullable DriverApplicantDetails applicantDetails,
            @Nullable DriverVehicleDetails vehicleDetails,
            DriverIdentityDocuments documents, @Nullable DriverEmergencyContact emergencyContact,
            DriverMarketingPreferences marketingPreferences, DriverLegalConsents legalConsents,
            DriverSubmissionState submissionState) {
        this.id = id;
        this.driverAccountId = driverAccountId;
        this.createdAt = createdAt;
        this.personalInfo = personalInfo;
        this.applicantDetails = applicantDetails;
        this.vehicleDetails = vehicleDetails;
        this.documents = documents;
        this.emergencyContact = emergencyContact;
        this.marketingPreferences = marketingPreferences;
        this.legalConsents = legalConsents;
        this.submissionState = submissionState;
    }

    public static DriverProfile startFor(UUID driverAccountId, Instant now) {
        return new DriverProfile(
            UUID.randomUUID(), driverAccountId, now,
            null, null, null, DriverIdentityDocuments.empty(), null,
            DriverMarketingPreferences.none(), DriverLegalConsents.none(), DriverSubmissionState.notSubmitted());
    }

    public static DriverProfile reconstitute(
            UUID id, UUID driverAccountId, Instant createdAt,
            @Nullable DriverPersonalInfo personalInfo, @Nullable DriverApplicantDetails applicantDetails,
            @Nullable DriverVehicleDetails vehicleDetails,
            DriverIdentityDocuments documents, @Nullable DriverEmergencyContact emergencyContact,
            DriverMarketingPreferences marketingPreferences, DriverLegalConsents legalConsents,
            DriverSubmissionState submissionState) {
        return new DriverProfile(id, driverAccountId, createdAt, personalInfo, applicantDetails, vehicleDetails,
            documents, emergencyContact, marketingPreferences, legalConsents, submissionState);
    }

    public void updatePersonalInfo(String firstName, String lastName, String province, String city) {
        requireEditable();
        this.personalInfo = new DriverPersonalInfo(firstName, lastName, province, city);
    }

    public void describeApplicant(DriverApplicantDetails details, LocalDate today) {
        requireEditable();
        details.requireAdultOn(today);
        this.applicantDetails = details;
    }

    public void updateDetails(String nationalIdNumber, VehicleType vehicleType, String vehiclePlateNumber, String vehicleColor) {
        requireEditable();
        this.vehicleDetails = new DriverVehicleDetails(vehicleType, vehiclePlateNumber, vehicleColor);
        this.documents = documents.withNationalIdNumber(nationalIdNumber);
    }

    public void updateEmergencyContact(String name, String relationship, String phone, @Nullable String address) {
        requireEditable();
        this.emergencyContact = new DriverEmergencyContact(name, relationship, phone, address);
    }

    public void attachDocument(DocumentType type, String url) {
        requireEditable();
        this.documents = documents.withDocument(type, url);
    }

    public void updateMarketingPreferences(boolean sms, boolean call, boolean email, boolean push, boolean chatApps) {
        this.marketingPreferences = new DriverMarketingPreferences(sms, call, email, push, chatApps);
    }

    public void acceptTerms(Instant now) {
        requireEditable();
        this.legalConsents = legalConsents.acceptTerms(now);
    }

    public void acceptPrivacy(Instant now) {
        requireEditable();
        this.legalConsents = legalConsents.acceptPrivacy(now);
    }

    public void acceptCodeOfConduct(Instant now) {
        requireEditable();
        this.legalConsents = legalConsents.acceptCodeOfConduct(now);
    }

    public void declareGoodStanding() {
        requireEditable();
        this.legalConsents = legalConsents.declareGoodStanding();
    }

    public void changeContactDetails(String province, String city, @Nullable String vehicleColor, DriverEmergencyContact contact) {
        if (personalInfo == null || vehicleDetails == null) {
            throw new DomainException("the profile is incomplete and cannot be edited yet");
        }
        this.personalInfo = new DriverPersonalInfo(personalInfo.firstName(), personalInfo.lastName(), province, city);
        this.vehicleDetails = new DriverVehicleDetails(vehicleDetails.vehicleType(), vehicleDetails.plateNumber(), vehicleColor);
        this.emergencyContact = contact;
    }

    public @Nullable String replaceProfilePhoto(String url) {
        var previous = documents.profilePhotoUrl();
        this.documents = documents.withDocument(DocumentType.PROFILE_PHOTO, url);
        return previous;
    }

    public @Nullable String renewDocument(DocumentType type, String url) {
        var previous = documents.urlOf(type);
        this.documents = documents.withDocument(type, url);
        return previous;
    }

    public void reopenForCorrections() {
        this.submissionState = DriverSubmissionState.notSubmitted();
    }

    private void requireEditable() {
        if (submissionState.submitted()) {
            throw new DomainException("the application is under review and cannot be changed");
        }
    }

    public void submit(Instant now) {
        List<String> missing = new ArrayList<>();

        if (personalInfo == null) missing.add("personal information (first name, last name, province, city)");
        if (applicantDetails == null) missing.add("date of birth");

        if (documents.profilePhotoUrl() == null) missing.add("profile photo");
        if (documents.nationalIdFrontUrl() == null) missing.add("national ID front photo");
        if (documents.nationalIdBackUrl() == null) missing.add("national ID back photo");
        if (isBlank(documents.nationalIdNumber())) missing.add("national ID number");
        if (isMissing(DocumentType.LICENSE_FRONT)) missing.add("driving license front photo");
        if (isMissing(DocumentType.LICENSE_BACK)) missing.add("driving license back photo");

        if (vehicleDetails == null) {
            missing.add("vehicle type");
        } else if (vehicleDetails.requiresRegistration()) {
            if (isBlank(vehicleDetails.plateNumber())) missing.add("vehicle plate number");
            if (isBlank(vehicleDetails.color())) missing.add("vehicle color");
            if (documents.vehicleRegistrationUrl() == null) missing.add("vehicle registration document");
        }

        if (emergencyContact == null) {
            missing.add("emergency contact name");
            missing.add("emergency contact relationship");
            missing.add("emergency contact phone");
        }

        if (!legalConsents.isComplete()) {
            if (legalConsents.acceptedTermsAt() == null) missing.add("Terms of Service consent");
            if (legalConsents.acceptedPrivacyAt() == null) missing.add("Privacy Policy consent");
            if (legalConsents.acceptedCodeOfConductAt() == null) missing.add("Code of Conduct consent");
            if (!legalConsents.declaredGoodStanding()) missing.add("good-standing declaration");
        }

        if (!missing.isEmpty()) {
            throw new DomainException("cannot submit driver profile, missing: " + String.join(", ", missing));
        }

        this.submissionState = submissionState.submit(now);
    }

    private boolean isMissing(DocumentType type) {
        var vehicleType = vehicleDetails == null ? null : vehicleDetails.vehicleType();
        return type.requiredFor(vehicleType) && documents.urlOf(type) == null;
    }

    private boolean isBlank(@Nullable String str) {
        return str == null || str.isBlank();
    }

    public UUID id() {
        return id;
    }

    public UUID driverAccountId() {
        return driverAccountId;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public @Nullable DriverPersonalInfo personalInfo() {
        return personalInfo;
    }

    public @Nullable DriverApplicantDetails applicantDetails() {
        return applicantDetails;
    }

    public @Nullable DriverVehicleDetails vehicleDetails() {
        return vehicleDetails;
    }

    public DriverIdentityDocuments documents() {
        return documents;
    }

    public @Nullable DriverEmergencyContact emergencyContact() {
        return emergencyContact;
    }

    public DriverMarketingPreferences marketingPreferences() {
        return marketingPreferences;
    }

    public DriverLegalConsents legalConsents() {
        return legalConsents;
    }

    public DriverSubmissionState submissionState() {
        return submissionState;
    }

    public boolean submitted() {
        return submissionState.submitted();
    }

    public @Nullable Instant submittedAt() {
        return submissionState.submittedAt();
    }
}
