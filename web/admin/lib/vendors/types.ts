export type BusinessStatus = "PENDING_REVIEW" | "REJECTED" | "ACTIVE" | "SUSPENDED" | "DEACTIVATED" | "DELETED";

export type VendorApplicationSummary = {
  id: string;
  legalName: string;
  displayName: string;
  businessType: string;
  status: BusinessStatus;
  rejectionReason: string | null;
  statusReason: string | null;
  submittedAt: string;
};

export type VendorApplicationOwner = {
  phoneNumber: string;
  fullName: string | null;
  idDocumentType: string | null;
  idFrontUrl: string | null;
  idBackUrl: string | null;
};

export type VendorApplicationDayHours = {
  dayOfWeek: string;
  opensAt: string;
  closesAt: string;
};

export type VendorApplicationLocation = {
  name: string;
  address: string;
  city: string;
  province: string;
  latitude: number;
  longitude: number;
  deliveryRadiusMeters: number;
  openingHours: VendorApplicationDayHours[];
};

export type VendorApplicationDetail = {
  summary: VendorApplicationSummary;
  businessPhoneNumber: string;
  businessEmail: string;
  certificateDocumentUrl: string | null;
  logoUrl: string | null;
  owner: VendorApplicationOwner | null;
  categories: string[];
  locations: VendorApplicationLocation[];
};

export type VendorAction = "approve" | "reject" | "suspend" | "reactivate" | "deactivate" | "delete";
