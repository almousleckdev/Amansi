import { beforeEach, describe, expect, it, vi } from "vitest";

const getToken = vi.fn();
const deleteToken = vi.fn();
const isSupported = vi.fn();
const registerPushToken = vi.fn();
const unregisterPushToken = vi.fn();
const register = vi.fn();

vi.mock("firebase/messaging", () => ({
  getMessaging: () => ({ name: "messaging" }),
  getToken: (...args: unknown[]) => getToken(...args),
  deleteToken: (...args: unknown[]) => deleteToken(...args),
  isSupported: () => isSupported(),
}));
vi.mock("firebase/app", () => ({ getApps: () => [], getApp: vi.fn(), initializeApp: () => ({ name: "app" }) }));
vi.mock("./push-token-api", () => ({
  registerPushToken: (...args: unknown[]) => registerPushToken(...args),
  unregisterPushToken: (...args: unknown[]) => unregisterPushToken(...args),
}));

import { disablePush, enablePush, restorePush } from "./web-push";

function configure() {
  vi.stubEnv("NEXT_PUBLIC_FIREBASE_API_KEY", "key");
  vi.stubEnv("NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN", "domain");
  vi.stubEnv("NEXT_PUBLIC_FIREBASE_PROJECT_ID", "project");
  vi.stubEnv("NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET", "bucket");
  vi.stubEnv("NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID", "sender");
  vi.stubEnv("NEXT_PUBLIC_FIREBASE_APP_ID", "app");
  vi.stubEnv("NEXT_PUBLIC_FIREBASE_VAPID_KEY", "vapid");
}

function browser(permission: NotificationPermission, requested: NotificationPermission = "granted") {
  const requestPermission = vi.fn().mockResolvedValue(requested);
  vi.stubGlobal("Notification", Object.assign(function Notification() {}, { permission, requestPermission }));
  Object.defineProperty(navigator, "serviceWorker", {
    configurable: true,
    value: { register, ready: Promise.resolve({}) },
  });
  return requestPermission;
}

describe("web push", () => {
  beforeEach(() => {
    vi.unstubAllEnvs();
    vi.unstubAllGlobals();
    [getToken, deleteToken, isSupported, registerPushToken, unregisterPushToken, register].forEach((mock) => mock.mockReset());
    isSupported.mockResolvedValue(true);
    register.mockResolvedValue({ scope: "/" });
    getToken.mockResolvedValue("browser-token");
    registerPushToken.mockResolvedValue(undefined);
    unregisterPushToken.mockResolvedValue(undefined);
    deleteToken.mockResolvedValue(true);
    configure();
  });

  it("asks permission, registers the worker and sends the browser token to the backend", async () => {
    const requestPermission = browser("default");

    expect(await enablePush()).toBe("granted");

    expect(requestPermission).toHaveBeenCalled();
    expect(register).toHaveBeenCalledWith("/firebase-messaging-sw.js");
    expect(getToken).toHaveBeenCalledWith({ name: "messaging" }, { vapidKey: "vapid", serviceWorkerRegistration: { scope: "/" } });
    expect(registerPushToken).toHaveBeenCalledWith("browser-token");
  });

  it("registers nothing when the user blocks notifications", async () => {
    browser("default", "denied");

    expect(await enablePush()).toBe("denied");

    expect(registerPushToken).not.toHaveBeenCalled();
  });

  it("does not ask again once the browser has already decided", async () => {
    const requestPermission = browser("denied");

    expect(await enablePush()).toBe("denied");

    expect(requestPermission).not.toHaveBeenCalled();
  });

  it("does nothing when Firebase is not configured", async () => {
    vi.stubEnv("NEXT_PUBLIC_FIREBASE_VAPID_KEY", "");
    const requestPermission = browser("default");

    expect(await enablePush()).toBe("unconfigured");

    expect(requestPermission).not.toHaveBeenCalled();
    expect(register).not.toHaveBeenCalled();
  });

  it("does nothing in a browser that cannot receive pushes", async () => {
    isSupported.mockResolvedValue(false);
    browser("default");

    expect(await enablePush()).toBe("unsupported");
  });

  it("registers the browser again on every visit once permission is granted", async () => {
    browser("granted");

    await restorePush();

    expect(registerPushToken).toHaveBeenCalledWith("browser-token");
  });

  it("does not register on a visit when permission was not granted", async () => {
    browser("default");

    await restorePush();

    expect(registerPushToken).not.toHaveBeenCalled();
  });

  it("logging out tells the backend, then forgets the browser token", async () => {
    browser("granted");

    await disablePush();

    expect(unregisterPushToken).toHaveBeenCalled();
    expect(deleteToken).toHaveBeenCalled();
  });

  it("logging out still forgets the browser token when the backend cannot be reached", async () => {
    browser("granted");
    unregisterPushToken.mockRejectedValue(new Error("offline"));

    await disablePush();

    expect(deleteToken).toHaveBeenCalled();
  });

  it("logging out does nothing when pushes were never turned on", async () => {
    browser("default");

    await disablePush();

    expect(unregisterPushToken).not.toHaveBeenCalled();
    expect(deleteToken).not.toHaveBeenCalled();
  });
});
