import { NextResponse } from "next/server";
import { backendFetch } from "@/lib/api/backend-fetch";
import { errorResponse } from "@/lib/api/error-response";
import { setApplyCookie } from "@/lib/apply/apply-cookies";
import { RIDER_STATUS_COOKIE } from "@/lib/apply/cookie-names";
import type { DriverAuthenticationResponse } from "@/lib/apply/driver-authentication-response";
import { invalidRequestResponse } from "@/lib/apply/invalid-request-response";
import { isValidCode } from "@/lib/apply/is-valid-code";
import { isValidPhone } from "@/lib/apply/is-valid-phone";
import { readJsonBody } from "@/lib/apply/read-json-body";
import type { RiderVerificationResult } from "@/lib/apply/rider-verification-result";

export async function POST(request: Request) {
  const body = await readJsonBody(request);
  if (!isValidPhone(body?.phoneNumber) || !isValidCode(body?.code)) {
    return invalidRequestResponse("A valid phone number and 4-digit code are required.");
  }

  try {
    const result = await backendFetch<DriverAuthenticationResponse>("/api/v1/driver/auth/otp/verify", {
      method: "POST",
      body: { phoneNumber: body.phoneNumber, code: body.code },
    });
    if (!result.approved && result.statusToken) {
      await setApplyCookie(RIDER_STATUS_COOKIE, result.statusToken);
    }
    const payload: RiderVerificationResult = {
      approved: result.approved,
      status: result.status,
      onboardingCompleted: Boolean(result.onboardingCompleted),
      statusReason: result.statusReason,
      canResubmit: result.canResubmit,
    };
    return NextResponse.json(payload);
  } catch (error) {
    return errorResponse(error);
  }
}
