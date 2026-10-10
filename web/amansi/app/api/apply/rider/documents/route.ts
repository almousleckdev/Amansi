import { NextResponse } from "next/server";
import { backendFetch } from "@/lib/api/backend-fetch";
import { errorResponse } from "@/lib/api/error-response";
import { readApplyCookie } from "@/lib/apply/apply-cookies";
import { RIDER_STATUS_COOKIE } from "@/lib/apply/cookie-names";
import { invalidRequestResponse } from "@/lib/apply/invalid-request-response";
import { isRiderDocumentType } from "@/lib/apply/is-rider-document-type";
import { sessionExpiredResponse } from "@/lib/apply/session-expired-response";

export async function POST(request: Request) {
  const token = await readApplyCookie(RIDER_STATUS_COOKIE);
  if (!token) return sessionExpiredResponse();

  const type = new URL(request.url).searchParams.get("type");
  if (!isRiderDocumentType(type)) return invalidRequestResponse("A valid document type is required.");

  try {
    const formData = await request.formData();
    const result = await backendFetch<{ url: string }>(`/api/v1/driver/profile/documents?type=${type}`, {
      method: "POST",
      token,
      body: formData,
    });
    return NextResponse.json(result);
  } catch (error) {
    return errorResponse(error);
  }
}
