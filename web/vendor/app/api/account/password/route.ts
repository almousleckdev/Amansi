import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import { changePasswordSchema } from "@/lib/validation/account-schemas";

export async function POST(request: Request) {
  const parsed = changePasswordSchema.safeParse(await request.json().catch(() => null));
  if (!parsed.success) {
    return NextResponse.json({ status: 400, detail: parsed.error.issues[0]?.message ?? "Invalid password." }, { status: 400 });
  }

  try {
    await apiFetch("/api/v1/vendor/staff/me/password", {
      method: "POST",
      body: { currentPassword: parsed.data.currentPassword, newPassword: parsed.data.newPassword },
    });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
