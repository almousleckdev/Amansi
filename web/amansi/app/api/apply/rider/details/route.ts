import { NextResponse } from "next/server";
import { backendFetch } from "@/lib/api/backend-fetch";
import { errorResponse } from "@/lib/api/error-response";
import { readApplyCookie } from "@/lib/apply/apply-cookies";
import { RIDER_STATUS_COOKIE } from "@/lib/apply/cookie-names";
import { invalidRequestResponse } from "@/lib/apply/invalid-request-response";
import { readJsonBody } from "@/lib/apply/read-json-body";
import { sessionExpiredResponse } from "@/lib/apply/session-expired-response";

export async function PUT(request: Request) {
  const token = await readApplyCookie(RIDER_STATUS_COOKIE);
  if (!token) return sessionExpiredResponse();

  const body = await readJsonBody(request);
  if (!body) return invalidRequestResponse("Vehicle information is required.");

  try {
    await backendFetch<void>("/api/v1/driver/profile/details", {
      method: "PUT",
      token,
      body: {
        nationalIdNumber: body.nationalIdNumber,
        vehicleType: body.vehicleType,
        vehiclePlateNumber: body.vehiclePlateNumber || null,
        vehicleColor: body.vehicleColor || null,
      },
    });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return errorResponse(error);
  }
}
