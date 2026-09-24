import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const FORWARDED_PARAMS = ["actorId", "action", "resourceType", "result", "from", "to", "page", "size"];

export async function GET(request: Request) {
  const incoming = new URL(request.url).searchParams;
  const forwarded = new URLSearchParams();
  for (const name of FORWARDED_PARAMS) {
    const value = incoming.get(name);
    if (value) forwarded.set(name, value);
  }

  try {
    return NextResponse.json(await apiFetch(`/api/v1/admin/audit-logs?${forwarded.toString()}`));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
