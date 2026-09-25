export type DriverAccountStatus =
  | "PENDING_APPROVAL"
  | "APPROVED"
  | "SUSPENDED"
  | "REJECTED"
  | "DEACTIVATED"
  | "DELETED";

export type DriverApplicationSummary = {
  id: string;
  phoneNumber: string;
  fullName: string | null;
  city: string | null;
  province: string | null;
  status: DriverAccountStatus;
  statusReason: string | null;
  submitted: boolean;
  submittedAt: string | null;
  createdAt: string;
};

export type DriverApplicationDetail = {
  summary: DriverApplicationSummary;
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
  } | null;
  emergencyContact: { name: string; relationship: string; phone: string; address: string | null } | null;
  consents: {
    acceptedTermsAt: string | null;
    acceptedPrivacyAt: string | null;
    acceptedCodeOfConductAt: string | null;
    declaredGoodStanding: boolean;
  } | null;
};

export type DriverAction = "approve" | "reject" | "suspend" | "reactivate" | "deactivate" | "delete";
