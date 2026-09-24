import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const ALLOWED_RESOURCES = new Set(["business", "locations", "staff"]);

type RouteContext = { params: Promise<{ path: string[] }> };

async function forward(request: Request, { params }: RouteContext) {
  const { path } = await params;
  if (!ALLOWED_RESOURCES.has(path[0])) {
    return NextResponse.json({ status: 404, detail: "Unknown restaurant resource." }, { status: 404 });
  }

  try {
    const hasBody = request.method === "POST" || request.method === "PUT";
    const body = hasBody ? await request.json().catch(() => undefined) : undefined;
    const target = path.map(encodeURIComponent).join("/");
    const result = await apiFetch(`/api/v1/vendor/${target}`, { method: request.method, body });
    return result === undefined ? new NextResponse(null, { status: 204 }) : NextResponse.json(result);
  } catch (error) {
    return apiErrorResponse(error);
  }
}

export const GET = forward;
export const POST = forward;
export const PUT = forward;
export const DELETE = forward;
