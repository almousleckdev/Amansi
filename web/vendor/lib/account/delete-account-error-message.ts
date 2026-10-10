import { ApiError } from "@/types/api-error";

export const PASSWORD_CONFIRMATION_FAILED = "PASSWORD_CONFIRMATION_FAILED";

const BLOCKED_MESSAGES: Record<string, string> = {
  [PASSWORD_CONFIRMATION_FAILED]: "The password is incorrect. Your account was not deleted.",
  ACCOUNT_DELETION_BLOCKED_BUSINESS_ACTIVE_ORDERS:
    "Your business cannot be closed while orders are still in progress. Wait until they are delivered or cancelled, then try again.",
  ACCOUNT_DELETION_BLOCKED_BUSINESS_OPEN_BOOKINGS:
    "Your business cannot be closed while table bookings are pending or accepted. Resolve them first, then try again.",
};

export function deleteAccountErrorMessage(error: unknown): string {
  if (error instanceof ApiError) {
    return (error.code ? BLOCKED_MESSAGES[error.code] : undefined) ?? error.message;
  }
  return "Could not delete the account.";
}
