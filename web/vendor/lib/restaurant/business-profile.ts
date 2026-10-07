export type BusinessProfile = {
  id: string;
  legalName: string;
  displayName: string;
  description: string | null;
  businessPhoneNumber: string;
  businessEmail: string;
  businessType: string;
  status: string;
  logoUrl: string | null;
  coverImageUrl: string | null;
};
