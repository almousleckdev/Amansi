import { NextResponse } from "next/server";
import { backendFetch } from "@/lib/api/backend-fetch";
import { errorResponse } from "@/lib/api/error-response";
import { setApplyCookie } from "@/lib/apply/apply-cookies";
import { VENDOR_ONBOARDING_COOKIE } from "@/lib/apply/cookie-names";
import { invalidRequestResponse } from "@/lib/apply/invalid-request-response";
import { isValidCode } from "@/lib/apply/is-valid-code";
import { isValidPhone } from "@/lib/apply/is-valid-phone";
import { readJsonBody } from "@/lib/apply/read-json-body";
import type { VendorAuthenticationResponse } from "@/lib/apply/vendor-authentication-response";
import type { VendorVerificationResult } from "@/lib/apply/vendor-verification-result";

export async function POST(request: Request) {
  const body = await readJsonBody(request);
  if (!isValidPhone(body?.phoneNumber) || !isValidCode(body?.code)) {
    return invalidRequestResponse("A valid phone number and 4-digit code are required.");
  }

  try {
    const result = await backendFetch<VendorAuthenticationResponse>("/api/v1/vendor/auth/otp/verify", {
      method: "POST",
      body: { phoneNumber: body.phoneNumber, code: body.code },
    });
    if (!result.linkedToBusiness && result.onboardingToken) {
      await setApplyCookie(VENDOR_ONBOARDING_COOKIE, result.onboardingToken);
    }
    const payload: VendorVerificationResult = { linkedToBusiness: result.linkedToBusiness };
    return NextResponse.json(payload);
  } catch (error) {
    return errorResponse(error);
  }
}
