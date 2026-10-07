import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function GET(request: Request) {
  const incoming = new URL(request.url).searchParams;
  const outgoing = new URLSearchParams();
  for (const name of ["status", "page", "size"]) {
    const value = incoming.get(name);
    if (value) outgoing.set(name, value);
  }

  try {
    return NextResponse.json(await apiFetch(`/api/v1/admin/driver-support-requests?${outgoing.toString()}`));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
