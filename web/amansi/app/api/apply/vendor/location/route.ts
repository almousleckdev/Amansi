import { NextResponse } from "next/server";
import { backendFetch } from "@/lib/api/backend-fetch";
import { errorResponse } from "@/lib/api/error-response";
import { clearApplyCookies, readApplyCookie } from "@/lib/apply/apply-cookies";
import { VENDOR_LOCATION_COOKIE } from "@/lib/apply/cookie-names";
import { invalidRequestResponse } from "@/lib/apply/invalid-request-response";
import { readJsonBody } from "@/lib/apply/read-json-body";
import { sessionExpiredResponse } from "@/lib/apply/session-expired-response";

export async function POST(request: Request) {
  const token = await readApplyCookie(VENDOR_LOCATION_COOKIE);
  if (!token) return sessionExpiredResponse();

  const body = await readJsonBody(request);
  if (!body) return invalidRequestResponse("A valid location is required.");

  try {
    const location = await backendFetch<unknown>("/api/v1/vendor/locations", { method: "POST", body, token });
    await clearApplyCookies(VENDOR_LOCATION_COOKIE);
    return NextResponse.json(location, { status: 201 });
  } catch (error) {
    return errorResponse(error);
  }
}
