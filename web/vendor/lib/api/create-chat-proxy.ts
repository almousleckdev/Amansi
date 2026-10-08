import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import type { ChatProxyConfig } from "./chat-proxy-config";
import type { ChatRouteContext } from "./chat-route-context";

export function createChatProxy({ backendBase, isAllowed }: ChatProxyConfig) {
  async function bodyOf(request: Request): Promise<unknown> {
    if (request.method !== "POST") return undefined;
    const type = request.headers.get("content-type") ?? "";
    return type.startsWith("multipart/form-data") ? await request.formData() : await request.json().catch(() => undefined);
  }

  async function forward(request: Request, { params }: ChatRouteContext) {
    const { path = [] } = await params;
    if (!isAllowed(request.method, path)) {
      return NextResponse.json({ status: 404, detail: "Unknown chat resource." }, { status: 404 });
    }
    try {
      const target = path.map(encodeURIComponent).join("/");
      const search = new URL(request.url).search;
      const result = await apiFetch(`${backendBase}/${target}${search}`, { method: request.method, body: await bodyOf(request) });
      return result === undefined ? new NextResponse(null, { status: 204 }) : NextResponse.json(result);
    } catch (error) {
      return apiErrorResponse(error);
    }
  }

  return { GET: forward, POST: forward, DELETE: forward };
}
