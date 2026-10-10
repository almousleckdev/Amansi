import { NextResponse } from "next/server";
import { backendFetch } from "@/lib/api/backend-fetch";
import { errorResponse } from "@/lib/api/error-response";
import { clearApplyCookies, readApplyCookie } from "@/lib/apply/apply-cookies";
import { RIDER_STATUS_COOKIE } from "@/lib/apply/cookie-names";
import { invalidRequestResponse } from "@/lib/apply/invalid-request-response";
import { readJsonBody } from "@/lib/apply/read-json-body";
import { sessionExpiredResponse } from "@/lib/apply/session-expired-response";

const MIN_PASSWORD_LENGTH = 8;

export async function POST(request: Request) {
  const token = await readApplyCookie(RIDER_STATUS_COOKIE);
  if (!token) return sessionExpiredResponse();

  const body = await readJsonBody(request);
  const password = body?.password;
  if (typeof password !== "string" || password.length < MIN_PASSWORD_LENGTH) {
    return invalidRequestResponse("A password of at least 8 characters is required.");
  }

  try {
    await backendFetch<void>("/api/v1/driver/auth/password/set", { method: "POST", token, body: { password } });
    await backendFetch<void>("/api/v1/driver/profile/consents", {
      method: "PUT",
      token,
      body: {
        terms: body?.terms === true,
        privacy: body?.privacy === true,
        codeOfConduct: body?.codeOfConduct === true,
        goodStanding: body?.goodStanding === true,
      },
    });
    await backendFetch<void>("/api/v1/driver/profile/submit", { method: "POST", token });
    await clearApplyCookies(RIDER_STATUS_COOKIE);
    return NextResponse.json({ status: "PENDING_APPROVAL" });
  } catch (error) {
    return errorResponse(error);
  }
}
