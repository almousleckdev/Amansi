import { NextResponse } from "next/server";
import { apiFetchPublic } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import { setSessionCookies } from "@/lib/auth/session";
import { loginSchema } from "@/lib/validation/login-schema";

type AdminAuthenticationResponse = {
  accessToken: string;
  refreshToken: string;
  mustChangePassword: boolean;
};

export async function POST(request: Request) {
  const body = await request.json().catch(() => null);
  const parsed = loginSchema.safeParse(body);
  if (!parsed.success) {
    return NextResponse.json({ message: "Username and password are required." }, { status: 400 });
  }

  try {
    const result = await apiFetchPublic<AdminAuthenticationResponse>("/api/v1/admin/auth/login", {
      method: "POST",
      body: parsed.data,
    });

    await setSessionCookies({ accessToken: result.accessToken, refreshToken: result.refreshToken });

    return NextResponse.json({ mustChangePassword: result.mustChangePassword });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
