import { NextResponse } from "next/server";
import { backendFetch } from "@/lib/api/backend-fetch";
import { errorResponse } from "@/lib/api/error-response";
import { invalidRequestResponse } from "@/lib/apply/invalid-request-response";
import { isValidPhone } from "@/lib/apply/is-valid-phone";
import { readJsonBody } from "@/lib/apply/read-json-body";

export async function POST(request: Request) {
  const body = await readJsonBody(request);
  if (!isValidPhone(body?.phoneNumber)) return invalidRequestResponse("A valid phone number is required.");

  try {
    await backendFetch<void>("/api/v1/driver/auth/otp/request", { method: "POST", body: { phoneNumber: body.phoneNumber } });
    return NextResponse.json({}, { status: 202 });
  } catch (error) {
    return errorResponse(error);
  }
}
