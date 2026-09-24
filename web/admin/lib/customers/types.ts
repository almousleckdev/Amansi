export type CustomerSignInMethod = "PHONE" | "GOOGLE" | "APPLE";

export type CustomerSummary = {
  id: string;
  phoneNumber: string | null;
  phoneVerified: boolean;
  signInMethods: CustomerSignInMethod[];
  hasPassword: boolean;
  registeredAt: string;
};

export type CustomerListPage = {
  items: CustomerSummary[];
  total: number;
  page: number;
  size: number;
};
