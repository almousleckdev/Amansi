import { afterEach, describe, expect, it, vi } from "vitest";
import { readFirebaseConfig } from "./read-firebase-config";
import { readVapidKey } from "./read-vapid-key";

const NAMES = [
  "NEXT_PUBLIC_FIREBASE_API_KEY",
  "NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN",
  "NEXT_PUBLIC_FIREBASE_PROJECT_ID",
  "NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET",
  "NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID",
  "NEXT_PUBLIC_FIREBASE_APP_ID",
];

function stubAll() {
  NAMES.forEach((name) => vi.stubEnv(name, `value-of-${name}`));
}

describe("readFirebaseConfig", () => {
  afterEach(() => vi.unstubAllEnvs());

  it("reads the web app config from the environment", () => {
    stubAll();

    expect(readFirebaseConfig()).toEqual({
      apiKey: "value-of-NEXT_PUBLIC_FIREBASE_API_KEY",
      authDomain: "value-of-NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN",
      projectId: "value-of-NEXT_PUBLIC_FIREBASE_PROJECT_ID",
      storageBucket: "value-of-NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET",
      messagingSenderId: "value-of-NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID",
      appId: "value-of-NEXT_PUBLIC_FIREBASE_APP_ID",
    });
  });

  it.each(NAMES)("is not configured when %s is missing", (missing) => {
    stubAll();
    vi.stubEnv(missing, "");

    expect(readFirebaseConfig()).toBeNull();
  });

  it("reads the web push key, or nothing when it is empty", () => {
    vi.stubEnv("NEXT_PUBLIC_FIREBASE_VAPID_KEY", "vapid-1");
    expect(readVapidKey()).toBe("vapid-1");

    vi.stubEnv("NEXT_PUBLIC_FIREBASE_VAPID_KEY", "");
    expect(readVapidKey()).toBeNull();
  });
});
