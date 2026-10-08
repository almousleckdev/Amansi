import { isSupported } from "firebase/messaging";
import { readFirebaseConfig } from "./read-firebase-config";
import { readVapidKey } from "./read-vapid-key";
import type { PushPermissionState } from "./push-permission-state";

export async function readPushPermission(): Promise<PushPermissionState> {
  if (typeof window === "undefined" || !("Notification" in window)) return "unsupported";
  if (readFirebaseConfig() === null || readVapidKey() === null) return "unconfigured";
  if (!(await isSupported().catch(() => false))) return "unsupported";
  return Notification.permission;
}
