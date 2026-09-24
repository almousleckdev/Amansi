import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import { profileSchema } from "@/lib/validation/account-schemas";

export async function PUT(request: Request) {
  const parsed = profileSchema.safeParse(await request.json().catch(() => null));
  if (!parsed.success) {
    return NextResponse.json({ status: 400, detail: "Check the profile details and try again." }, { status: 400 });
  }

  try {
    return NextResponse.json(await apiFetch("/api/v1/admin/users/me", { method: "PUT", body: parsed.data }));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
