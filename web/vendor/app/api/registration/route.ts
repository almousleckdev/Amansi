import { NextResponse } from "next/server";
import { env } from "@/lib/config/env";
import { getOnboardingToken, setSessionCookies } from "@/lib/auth/session";
import { ApiError } from "@/types/api-error";
import { type ProblemDetail } from "@/types/problem-detail";
import { apiErrorResponse } from "@/lib/api/route-helpers";

type BusinessRegistrationResponse = {
  businessId: string;
  status: string;
  accessToken: string;
  refreshToken: string;
};

export async function POST(request: Request) {
  const onboardingToken = await getOnboardingToken();
  if (!onboardingToken) {
    return NextResponse.json({ status: 401, detail: "Your registration session has expired. Please log in again." }, { status: 401 });
  }

  try {
    const formData = await request.formData();
    const response = await fetch(`${env.NEXT_PUBLIC_API_BASE_URL}/api/v1/vendor/registration`, {
      method: "POST",
      headers: { Authorization: `Bearer ${onboardingToken}` },
      body: formData,
      cache: "no-store",
    });

    if (!response.ok) {
      const problem = (await response.json().catch(() => null)) as ProblemDetail | null;
      throw new ApiError(problem ?? { status: response.status, detail: "Registration failed" });
    }

    const result = (await response.json()) as BusinessRegistrationResponse;
    await setSessionCookies({ accessToken: result.accessToken, refreshToken: result.refreshToken });

    return NextResponse.json({ businessId: result.businessId, status: result.status });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
