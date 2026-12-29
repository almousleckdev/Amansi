import type { DriverApplicationSummary } from "./driver-application-summary";

export type DriverApplicationDetail = {
  summary: DriverApplicationSummary;
  applicant: { dateOfBirth: string; workType: string | null; gender: string | null } | null;
  vehicle: { vehicleType: string; plateNumber: string | null; color: string | null } | null;
  documents: {
    nationalIdNumber: string | null;
    profilePhotoUrl: string | null;
    nationalIdFrontUrl: string | null;
    nationalIdBackUrl: string | null;
    drivingLicenseFrontUrl: string | null;
    drivingLicenseBackUrl: string | null;
    vehicleRegistrationUrl: string | null;
    commercialPermitUrl: string | null;
    insuranceUrl: string | null;
    healthCertificateUrl: string | null;
  } | null;
  emergencyContact: { name: string; relationship: string; phone: string; address: string | null } | null;
  consents: {
    acceptedTermsAt: string | null;
    acceptedPrivacyAt: string | null;
    acceptedCodeOfConductAt: string | null;
    declaredGoodStanding: boolean;
  } | null;
};
