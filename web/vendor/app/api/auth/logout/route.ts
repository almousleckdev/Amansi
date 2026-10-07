import { NextResponse } from "next/server";
import { env } from "@/lib/config/env";
import { clearSessionCookies, getAccessToken } from "@/lib/auth/session";

async function endServerSession(): Promise<void> {
  const accessToken = await getAccessToken();
  if (!accessToken) return;
  await fetch(`${env.NEXT_PUBLIC_API_BASE_URL}/api/v1/vendor/auth/logout`, {
    method: "POST",
    headers: { Authorization: `Bearer ${accessToken}` },
    cache: "no-store",
  }).catch(() => undefined);
}

export async function POST() {
  await endServerSession();
  await clearSessionCookies();
  return new NextResponse(null, { status: 204 });
}
