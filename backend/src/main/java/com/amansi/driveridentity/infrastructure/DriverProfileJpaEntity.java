package com.amansi.driveridentity.infrastructure;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

@Entity
@Table(name = "driver_profile", schema = "driveridentity")
public class DriverProfileJpaEntity {
    @Id
    private UUID id;
    private UUID driverAccountId;
    private String firstName;
    private String lastName;
    private String province;
    private String city;
    private LocalDate dateOfBirth;
    private String workType;
    private String gender;
    private String profilePhotoUrl;
    private String nationalIdFrontUrl;
    private String nationalIdBackUrl;
    private String nationalIdNumber;
    private String drivingLicenseFrontUrl;
    private String drivingLicenseBackUrl;
    private String vehicleType;
    private String vehiclePlateNumber;
    private String vehicleColor;
    private String vehicleRegistrationUrl;
    private String commercialPermitUrl;
    private String insuranceUrl;
    private String healthCertificateUrl;
    private String emergencyContactName;
    private String emergencyContactRelationship;
    private String emergencyContactPhone;
    private String emergencyContactAddress;
    private boolean marketingSmsConsent;
    private boolean marketingCallConsent;
    private boolean marketingEmailConsent;
    private boolean marketingPushConsent;
    private boolean marketingChatAppsConsent;
    private Instant acceptedTermsAt;
    private Instant acceptedPrivacyAt;
    private Instant acceptedCodeOfConductAt;
    private boolean declaredGoodStanding;
    private boolean submitted;
    private Instant submittedAt;
    private Instant createdAt;

    public UUID getId() { return id; }
    public UUID getDriverAccountId() { return driverAccountId; }
    public String getFirstName() { return firstName; }
    public String getLastName() { return lastName; }
    public String getProvince() { return province; }
    public String getCity() { return city; }
    public LocalDate getDateOfBirth() { return dateOfBirth; }
    public String getWorkType() { return workType; }
    public String getGender() { return gender; }
    public String getProfilePhotoUrl() { return profilePhotoUrl; }
    public String getNationalIdFrontUrl() { return nationalIdFrontUrl; }
    public String getNationalIdBackUrl() { return nationalIdBackUrl; }
    public String getNationalIdNumber() { return nationalIdNumber; }
    public String getDrivingLicenseFrontUrl() { return drivingLicenseFrontUrl; }
    public String getDrivingLicenseBackUrl() { return drivingLicenseBackUrl; }
    public String getVehicleType() { return vehicleType; }
    public String getVehiclePlateNumber() { return vehiclePlateNumber; }
    public String getVehicleColor() { return vehicleColor; }
    public String getVehicleRegistrationUrl() { return vehicleRegistrationUrl; }
    public String getCommercialPermitUrl() { return commercialPermitUrl; }
    public String getInsuranceUrl() { return insuranceUrl; }
    public String getHealthCertificateUrl() { return healthCertificateUrl; }
    public String getEmergencyContactName() { return emergencyContactName; }
    public String getEmergencyContactRelationship() { return emergencyContactRelationship; }
    public String getEmergencyContactPhone() { return emergencyContactPhone; }
    public String getEmergencyContactAddress() { return emergencyContactAddress; }
    public boolean isMarketingSmsConsent() { return marketingSmsConsent; }
    public boolean isMarketingCallConsent() { return marketingCallConsent; }
    public boolean isMarketingEmailConsent() { return marketingEmailConsent; }
    public boolean isMarketingPushConsent() { return marketingPushConsent; }
    public boolean isMarketingChatAppsConsent() { return marketingChatAppsConsent; }
    public Instant getAcceptedTermsAt() { return acceptedTermsAt; }
    public Instant getAcceptedPrivacyAt() { return acceptedPrivacyAt; }
    public Instant getAcceptedCodeOfConductAt() { return acceptedCodeOfConductAt; }
    public boolean isDeclaredGoodStanding() { return declaredGoodStanding; }
    public boolean isSubmitted() { return submitted; }
    public Instant getSubmittedAt() { return submittedAt; }
    public Instant getCreatedAt() { return createdAt; }

    public void setId(UUID id) { this.id = id; }
    public void setDriverAccountId(UUID driverAccountId) { this.driverAccountId = driverAccountId; }
    public void setFirstName(String firstName) { this.firstName = firstName; }
    public void setLastName(String lastName) { this.lastName = lastName; }
    public void setProvince(String province) { this.province = province; }
    public void setCity(String city) { this.city = city; }
    public void setDateOfBirth(LocalDate dateOfBirth) { this.dateOfBirth = dateOfBirth; }
    public void setWorkType(String workType) { this.workType = workType; }
    public void setGender(String gender) { this.gender = gender; }
    public void setProfilePhotoUrl(String profilePhotoUrl) { this.profilePhotoUrl = profilePhotoUrl; }
    public void setNationalIdFrontUrl(String nationalIdFrontUrl) { this.nationalIdFrontUrl = nationalIdFrontUrl; }
    public void setNationalIdBackUrl(String nationalIdBackUrl) { this.nationalIdBackUrl = nationalIdBackUrl; }
    public void setNationalIdNumber(String nationalIdNumber) { this.nationalIdNumber = nationalIdNumber; }
    public void setDrivingLicenseFrontUrl(String drivingLicenseFrontUrl) { this.drivingLicenseFrontUrl = drivingLicenseFrontUrl; }
    public void setDrivingLicenseBackUrl(String drivingLicenseBackUrl) { this.drivingLicenseBackUrl = drivingLicenseBackUrl; }
    public void setVehicleType(String vehicleType) { this.vehicleType = vehicleType; }
    public void setVehiclePlateNumber(String vehiclePlateNumber) { this.vehiclePlateNumber = vehiclePlateNumber; }
    public void setVehicleColor(String vehicleColor) { this.vehicleColor = vehicleColor; }
    public void setVehicleRegistrationUrl(String vehicleRegistrationUrl) { this.vehicleRegistrationUrl = vehicleRegistrationUrl; }
    public void setCommercialPermitUrl(String commercialPermitUrl) { this.commercialPermitUrl = commercialPermitUrl; }
    public void setInsuranceUrl(String insuranceUrl) { this.insuranceUrl = insuranceUrl; }
    public void setHealthCertificateUrl(String healthCertificateUrl) { this.healthCertificateUrl = healthCertificateUrl; }
    public void setEmergencyContactName(String emergencyContactName) { this.emergencyContactName = emergencyContactName; }
    public void setEmergencyContactRelationship(String emergencyContactRelationship) { this.emergencyContactRelationship = emergencyContactRelationship; }
    public void setEmergencyContactPhone(String emergencyContactPhone) { this.emergencyContactPhone = emergencyContactPhone; }
    public void setEmergencyContactAddress(String emergencyContactAddress) { this.emergencyContactAddress = emergencyContactAddress; }
    public void setMarketingSmsConsent(boolean marketingSmsConsent) { this.marketingSmsConsent = marketingSmsConsent; }
    public void setMarketingCallConsent(boolean marketingCallConsent) { this.marketingCallConsent = marketingCallConsent; }
    public void setMarketingEmailConsent(boolean marketingEmailConsent) { this.marketingEmailConsent = marketingEmailConsent; }
    public void setMarketingPushConsent(boolean marketingPushConsent) { this.marketingPushConsent = marketingPushConsent; }
    public void setMarketingChatAppsConsent(boolean marketingChatAppsConsent) { this.marketingChatAppsConsent = marketingChatAppsConsent; }
    public void setAcceptedTermsAt(Instant acceptedTermsAt) { this.acceptedTermsAt = acceptedTermsAt; }
    public void setAcceptedPrivacyAt(Instant acceptedPrivacyAt) { this.acceptedPrivacyAt = acceptedPrivacyAt; }
    public void setAcceptedCodeOfConductAt(Instant acceptedCodeOfConductAt) { this.acceptedCodeOfConductAt = acceptedCodeOfConductAt; }
    public void setDeclaredGoodStanding(boolean declaredGoodStanding) { this.declaredGoodStanding = declaredGoodStanding; }
    public void setSubmitted(boolean submitted) { this.submitted = submitted; }
    public void setSubmittedAt(Instant submittedAt) { this.submittedAt = submittedAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
