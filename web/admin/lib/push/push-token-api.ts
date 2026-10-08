import { clientFetch } from "@/lib/api/client";

const PUSH_TOKEN_PATH = "/api/push-token";
const PANEL_LOCALE = "en";

export const registerPushToken = (token: string) =>
  clientFetch<void>(PUSH_TOKEN_PATH, { method: "PUT", body: { token, platform: "WEB", locale: PANEL_LOCALE } });

export const unregisterPushToken = () => clientFetch<void>(PUSH_TOKEN_PATH, { method: "DELETE" });
