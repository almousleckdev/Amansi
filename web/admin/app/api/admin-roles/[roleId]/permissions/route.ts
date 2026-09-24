import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function PUT(request: Request, { params }: { params: Promise<{ roleId: string }> }) {
  const { roleId } = await params;

  try {
    const body = await request.json();
    await apiFetch(`/api/v1/admin/roles/${encodeURIComponent(roleId)}/permissions`, { method: "PUT", body });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
