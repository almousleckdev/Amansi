import type { CustomerSignInMethod } from "./types";

export const SIGN_IN_METHOD_LABELS: Record<CustomerSignInMethod, string> = {
  PHONE: "Phone",
  GOOGLE: "Google",
  APPLE: "Apple",
};

export const CUSTOMERS_PAGE_SIZE = 20;
