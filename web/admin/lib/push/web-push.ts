import { deleteToken, getMessaging, getToken } from "firebase/messaging";
import { firebaseAppFor } from "./firebase-app";
import { readFirebaseConfig } from "./read-firebase-config";
import { readPushPermission } from "./read-push-permission";
import { readVapidKey } from "./read-vapid-key";
import { registerPushToken, unregisterPushToken } from "./push-token-api";
import type { PushPermissionState } from "./push-permission-state";

const SERVICE_WORKER_PATH = "/firebase-messaging-sw.js";

function messagingOrNull() {
  const config = readFirebaseConfig();
  return config === null ? null : getMessaging(firebaseAppFor(config));
}

async function registerThisBrowser(): Promise<void> {
  const messaging = messagingOrNull();
  const vapidKey = readVapidKey();
  if (messaging === null || vapidKey === null) return;
  const serviceWorkerRegistration = await navigator.serviceWorker.register(SERVICE_WORKER_PATH);
  await navigator.serviceWorker.ready;
  const token = await getToken(messaging, { vapidKey, serviceWorkerRegistration });
  if (token.length > 0) await registerPushToken(token);
}

export async function enablePush(): Promise<PushPermissionState> {
  const current = await readPushPermission();
  if (current !== "default" && current !== "granted") return current;
  const permission = current === "granted" ? current : await Notification.requestPermission();
  if (permission === "granted") await registerThisBrowser();
  return permission;
}

export async function restorePush(): Promise<void> {
  if ((await readPushPermission()) === "granted") await registerThisBrowser();
}

export async function disablePush(): Promise<void> {
  if ((await readPushPermission()) !== "granted") return;
  await unregisterPushToken().catch(() => undefined);
  const messaging = messagingOrNull();
  if (messaging !== null) await deleteToken(messaging).catch(() => undefined);
}
