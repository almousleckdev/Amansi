import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const FORWARDED_PARAMS = ["riderOnly", "visibility", "rating", "search", "reportedOnly", "from", "to", "page", "size"];

export async function GET(request: Request) {
  const incoming = new URL(request.url).searchParams;
  const outgoing = new URLSearchParams();
  for (const name of FORWARDED_PARAMS) {
    const value = incoming.get(name);
    if (value) outgoing.set(name, value);
  }

  try {
    return NextResponse.json(await apiFetch(`/api/v1/admin/reviews?${outgoing.toString()}`));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
