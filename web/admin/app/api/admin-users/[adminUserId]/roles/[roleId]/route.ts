import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

type RouteContext = { params: Promise<{ adminUserId: string; roleId: string }> };

async function changeRole(method: "POST" | "DELETE", { params }: RouteContext) {
  const { adminUserId, roleId } = await params;

  try {
    await apiFetch(`/api/v1/admin/users/${encodeURIComponent(adminUserId)}/roles/${encodeURIComponent(roleId)}`, { method });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}

export async function POST(_request: Request, context: RouteContext) {
  return changeRole("POST", context);
}

export async function DELETE(_request: Request, context: RouteContext) {
  return changeRole("DELETE", context);
}
