import { NextResponse } from "next/server";
import { apiFetchPublic } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import { phoneRequestSchema } from "@/lib/validation/auth-schema";

export async function POST(request: Request) {
  const body = await request.json().catch(() => null);
  const parsed = phoneRequestSchema.safeParse(body);
  if (!parsed.success) {
    return NextResponse.json({ message: "A valid phone number is required." }, { status: 400 });
  }

  try {
    await apiFetchPublic<void>("/api/v1/vendor/auth/otp/request", {
      method: "POST",
      body: parsed.data,
    });
    return NextResponse.json({}, { status: 202 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
