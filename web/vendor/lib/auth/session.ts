import "server-only";
import { cookies } from "next/headers";
import { env } from "@/lib/config/env";
import {
  ACCESS_TOKEN_COOKIE,
  ACCESS_TOKEN_MAX_AGE_SECONDS,
  ONBOARDING_TOKEN_COOKIE,
  ONBOARDING_TOKEN_MAX_AGE_SECONDS,
  REFRESH_TOKEN_COOKIE,
  REFRESH_TOKEN_MAX_AGE_SECONDS,
} from "./constants";
import type { TokenPair } from "./token-pair";

function cookieOptions(maxAgeSeconds: number) {
  return {
    httpOnly: true,
    secure: env.NODE_ENV === "production",
    sameSite: "lax" as const,
    path: "/",
    maxAge: maxAgeSeconds,
  };
}

export async function setSessionCookies(tokens: TokenPair): Promise<void> {
  const store = await cookies();
  store.set(ACCESS_TOKEN_COOKIE, tokens.accessToken, cookieOptions(ACCESS_TOKEN_MAX_AGE_SECONDS));
  store.set(REFRESH_TOKEN_COOKIE, tokens.refreshToken, cookieOptions(REFRESH_TOKEN_MAX_AGE_SECONDS));
  store.delete(ONBOARDING_TOKEN_COOKIE);
}

export async function setOnboardingCookie(onboardingToken: string): Promise<void> {
  const store = await cookies();
  store.set(ONBOARDING_TOKEN_COOKIE, onboardingToken, cookieOptions(ONBOARDING_TOKEN_MAX_AGE_SECONDS));
}

export async function clearSessionCookies(): Promise<void> {
  const store = await cookies();
  store.delete(ACCESS_TOKEN_COOKIE);
  store.delete(REFRESH_TOKEN_COOKIE);
  store.delete(ONBOARDING_TOKEN_COOKIE);
}

export async function getAccessToken(): Promise<string | undefined> {
  const store = await cookies();
  return store.get(ACCESS_TOKEN_COOKIE)?.value;
}

export async function getRefreshToken(): Promise<string | undefined> {
  const store = await cookies();
  return store.get(REFRESH_TOKEN_COOKIE)?.value;
}

export async function getOnboardingToken(): Promise<string | undefined> {
  const store = await cookies();
  return store.get(ONBOARDING_TOKEN_COOKIE)?.value;
}
