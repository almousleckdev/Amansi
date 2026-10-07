import { NextResponse } from "next/server";
import { LOGIN_PATH } from "@/lib/auth/constants";
import { clearSessionCookies } from "@/lib/auth/session";

export async function GET(request: Request) {
  await clearSessionCookies();
  return NextResponse.redirect(new URL(LOGIN_PATH, request.url));
}
