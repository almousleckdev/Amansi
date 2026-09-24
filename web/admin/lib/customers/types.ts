export type CustomerSignInMethod = "PHONE" | "GOOGLE" | "APPLE";

export type CustomerAccountStatus = "ACTIVE" | "BLOCKED" | "DELETED";

export type CustomerAction = "block" | "unblock" | "delete";

export type CustomerSummary = {
  id: string;
  phoneNumber: string | null;
  phoneVerified: boolean;
  signInMethods: CustomerSignInMethod[];
  hasPassword: boolean;
  status: CustomerAccountStatus;
  statusReason: string | null;
  statusChangedAt: string | null;
  registeredAt: string;
};

export type CustomerListPage = {
  items: CustomerSummary[];
  total: number;
  page: number;
  size: number;
};
