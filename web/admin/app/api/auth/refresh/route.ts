import { cookies } from "next/headers";
import { NextResponse } from "next/server";
import { refreshAccessToken } from "@/lib/api/server";
import {
  DEFAULT_AUTHENTICATED_PATH,
  SESSION_EXPIRED_PATH,
  SESSION_REFRESHED_COOKIE,
  SESSION_REFRESHED_MAX_AGE_SECONDS,
} from "@/lib/auth/constants";

export async function GET(request: Request) {
  const store = await cookies();
  if (store.has(SESSION_REFRESHED_COOKIE)) {
    return NextResponse.redirect(new URL(SESSION_EXPIRED_PATH, request.url));
  }

  const accessToken = await refreshAccessToken();
  if (!accessToken) {
    return NextResponse.redirect(new URL(SESSION_EXPIRED_PATH, request.url));
  }

  store.set(SESSION_REFRESHED_COOKIE, "1", {
    httpOnly: true,
    sameSite: "lax",
    path: "/",
    maxAge: SESSION_REFRESHED_MAX_AGE_SECONDS,
  });
  return NextResponse.redirect(new URL(DEFAULT_AUTHENTICATED_PATH, request.url));
}
