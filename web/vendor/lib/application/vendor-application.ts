export type VendorApplication = {
  status: string;
  rejectionReason: string | null;
  canResubmit: boolean;
  resubmissionCount: number;
  legalName: string;
  displayName: string;
  businessPhoneNumber: string;
  businessEmail: string;
  businessType: string;
  primaryCategoryId: string | null;
  additionalCategoryIds: string[];
  certificateUrl: string | null;
  logoUrl: string | null;
  ownerFullName: string | null;
  ownerIdDocumentType: string | null;
  ownerIdFrontUrl: string | null;
  ownerIdBackUrl: string | null;
};
