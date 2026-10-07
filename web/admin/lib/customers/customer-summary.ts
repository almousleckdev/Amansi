import type { CustomerSignInMethod } from "./customer-sign-in-method";
import type { CustomerAccountStatus } from "./customer-account-status";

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
