import { NextResponse, type NextRequest } from "next/server";
import {
  ACCESS_TOKEN_COOKIE,
  DEFAULT_AUTHENTICATED_PATH,
  LOGIN_PATH,
  ONBOARDING_TOKEN_COOKIE,
  REGISTER_PATH,
} from "@/lib/auth/constants";

const PUBLIC_PATHS = new Set([LOGIN_PATH]);

export function proxy(request: NextRequest) {
  const hasSession = request.cookies.has(ACCESS_TOKEN_COOKIE);
  const hasOnboardingSession = request.cookies.has(ONBOARDING_TOKEN_COOKIE);
  const { pathname } = request.nextUrl;
  const isPublicPath = PUBLIC_PATHS.has(pathname);
  const isRegisterPath = pathname === REGISTER_PATH;

  if (!hasSession && !hasOnboardingSession && !isPublicPath) {
    const loginUrl = new URL(LOGIN_PATH, request.url);
    loginUrl.searchParams.set("next", pathname);
    return NextResponse.redirect(loginUrl);
  }

  if (hasOnboardingSession && !hasSession && !isRegisterPath && !isPublicPath) {
    return NextResponse.redirect(new URL(REGISTER_PATH, request.url));
  }

  if (hasSession && (isPublicPath || isRegisterPath)) {
    return NextResponse.redirect(new URL(DEFAULT_AUTHENTICATED_PATH, request.url));
  }

  return NextResponse.next();
}

export const config = {
  matcher: ["/((?!api|_next/static|_next/image|favicon.ico|logo|firebase-messaging-sw.js).*)"],
};
