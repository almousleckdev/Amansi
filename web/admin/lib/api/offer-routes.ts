import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

type IdContext = { params: Promise<{ id: string }> };
type ActionContext = { params: Promise<{ id: string; action: string }> };

export function listHandler(backendPath: string, forwarded: string[]) {
  return async function GET(request: Request) {
    const incoming = new URL(request.url).searchParams;
    const outgoing = new URLSearchParams();
    for (const name of [...forwarded, "page", "size"]) {
      const value = incoming.get(name);
      if (value) outgoing.set(name, value);
    }
    try {
      return NextResponse.json(await apiFetch(`${backendPath}?${outgoing.toString()}`));
    } catch (error) {
      return apiErrorResponse(error);
    }
  };
}

export function readHandler(backendPath: string) {
  return async function GET() {
    try {
      return NextResponse.json(await apiFetch(backendPath));
    } catch (error) {
      return apiErrorResponse(error);
    }
  };
}

export function replaceHandler(backendPath: string) {
  return async function PUT(request: Request) {
    try {
      return NextResponse.json(await apiFetch(backendPath, { method: "PUT", body: await request.json() }));
    } catch (error) {
      return apiErrorResponse(error);
    }
  };
}

export function createHandler(backendPath: string) {
  return async function POST(request: Request) {
    try {
      return NextResponse.json(await apiFetch(backendPath, { method: "POST", body: await request.json() }), { status: 201 });
    } catch (error) {
      return apiErrorResponse(error);
    }
  };
}

export function updateHandler(backendPath: string) {
  return async function PUT(request: Request, { params }: IdContext) {
    const { id } = await params;
    try {
      return NextResponse.json(await apiFetch(`${backendPath}/${encodeURIComponent(id)}`, { method: "PUT", body: await request.json() }));
    } catch (error) {
      return apiErrorResponse(error);
    }
  };
}

export function actionHandler(backendPath: string, actions: string[]) {
  const allowed = new Set(actions);
  return async function POST(request: Request, { params }: ActionContext) {
    const { id, action } = await params;
    if (!allowed.has(action)) {
      return NextResponse.json({ status: 404, detail: "Unknown action." }, { status: 404 });
    }
    try {
      const text = await request.text();
      const body = text === "" ? undefined : JSON.parse(text);
      return NextResponse.json(await apiFetch(`${backendPath}/${encodeURIComponent(id)}/${action}`, { method: "POST", body }));
    } catch (error) {
      return apiErrorResponse(error);
    }
  };
}
