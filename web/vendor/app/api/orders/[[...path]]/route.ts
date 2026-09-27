import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const ACTIONS = new Set(["accept", "reject", "prepare", "ready", "cancel"]);

type RouteContext = { params: Promise<{ path?: string[] }> };

function isKnownPath(path: string[]): boolean {
  if (path.length === 0) {
    return true;
  }
  if (path.length === 1) {
    return path[0] === "counts" || UUID_PATTERN.test(path[0]);
  }
  return path.length === 2 && UUID_PATTERN.test(path[0]) && ACTIONS.has(path[1]);
}

async function forward(request: Request, { params }: RouteContext) {
  const { path = [] } = await params;
  if (!isKnownPath(path)) {
    return NextResponse.json({ status: 404, detail: "Unknown order resource." }, { status: 404 });
  }

  try {
    const hasBody = request.method === "POST" && path.length === 2;
    const body = hasBody ? await request.json().catch(() => undefined) : undefined;
    const target = path.map(encodeURIComponent).join("/");
    const search = new URL(request.url).search;
    const result = await apiFetch(`/api/v1/vendor/orders${target === "" ? "" : `/${target}`}${search}`, {
      method: request.method,
      body,
    });
    return result === undefined ? new NextResponse(null, { status: 204 }) : NextResponse.json(result);
  } catch (error) {
    return apiErrorResponse(error);
  }
}

export const GET = forward;
export const POST = forward;
