import { NextResponse } from "next/server";
import { apiFetchPublic } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import { handleAuthenticationResult } from "@/lib/auth/handle-authentication-result";
import { passwordLoginSchema } from "@/lib/validation/auth-schema";

type VendorStaffAuthenticationResponse = {
  linkedToBusiness: boolean;
  accessToken: string | null;
  refreshToken: string | null;
  onboardingToken: string | null;
  staffAccountId: string | null;
};

export async function POST(request: Request) {
  const body = await request.json().catch(() => null);
  const parsed = passwordLoginSchema.safeParse(body);
  if (!parsed.success) {
    return NextResponse.json({ message: "Phone number and password are required." }, { status: 400 });
  }

  try {
    const result = await apiFetchPublic<VendorStaffAuthenticationResponse>("/api/v1/vendor/auth/password/login", {
      method: "POST",
      body: parsed.data,
    });

    return NextResponse.json(await handleAuthenticationResult(result));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
