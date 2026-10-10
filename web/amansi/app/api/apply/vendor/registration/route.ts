import { NextResponse } from "next/server";
import { backendFetch } from "@/lib/api/backend-fetch";
import { errorResponse } from "@/lib/api/error-response";
import { clearApplyCookies, readApplyCookie, setApplyCookie } from "@/lib/apply/apply-cookies";
import { VENDOR_LOCATION_COOKIE, VENDOR_ONBOARDING_COOKIE } from "@/lib/apply/cookie-names";
import { sessionExpiredResponse } from "@/lib/apply/session-expired-response";
import type { VendorRegistrationResponse } from "@/lib/apply/vendor-registration-response";

export async function POST(request: Request) {
  const onboardingToken = await readApplyCookie(VENDOR_ONBOARDING_COOKIE);
  if (!onboardingToken) return sessionExpiredResponse();

  try {
    const formData = await request.formData();
    const result = await backendFetch<VendorRegistrationResponse>("/api/v1/vendor/registration", {
      method: "POST",
      body: formData,
      token: onboardingToken,
    });
    await setApplyCookie(VENDOR_LOCATION_COOKIE, result.accessToken);
    await clearApplyCookies(VENDOR_ONBOARDING_COOKIE);
    return NextResponse.json({ businessId: result.businessId, status: result.status });
  } catch (error) {
    return errorResponse(error);
  }
}
