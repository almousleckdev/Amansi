import { ApiError } from "@/lib/api/api-error";

export function isSessionExpired(error: unknown): boolean {
  return error instanceof ApiError && error.code === "SESSION_EXPIRED";
}
