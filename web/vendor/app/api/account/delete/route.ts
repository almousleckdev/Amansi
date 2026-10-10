import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import { clearSessionCookies } from "@/lib/auth/session";

export async function POST(request: Request) {
  const { password } = (await request.json().catch(() => ({}))) as { password?: string };
  try {
    await apiFetch("/api/v1/vendor/staff/me/delete", { method: "POST", body: { password: password ?? null } });
  } catch (error) {
    return apiErrorResponse(error);
  }
  await clearSessionCookies();
  return new NextResponse(null, { status: 204 });
}
