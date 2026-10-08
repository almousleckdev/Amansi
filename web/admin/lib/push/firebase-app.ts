import { getApp, getApps, initializeApp, type FirebaseApp } from "firebase/app";
import type { FirebaseConfig } from "./firebase-config";

export function firebaseAppFor(config: FirebaseConfig): FirebaseApp {
  return getApps().length > 0 ? getApp() : initializeApp(config);
}
