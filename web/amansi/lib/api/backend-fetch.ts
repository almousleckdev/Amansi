import "server-only";
import { API_BASE_URL } from "@/lib/config/backend";
import { ApiError } from "./api-error";
import type { BackendRequest } from "./backend-request";
import type { ProblemDetail } from "./problem-detail";

function encodeBody(body: unknown): BodyInit | undefined {
  if (body === undefined) return undefined;
  return body instanceof FormData ? body : JSON.stringify(body);
}

async function readBody<T>(response: Response): Promise<T> {
  const text = await response.text();
  return (text.length > 0 ? JSON.parse(text) : undefined) as T;
}

export async function backendFetch<T>(path: string, request: BackendRequest = {}): Promise<T> {
  const { method = "GET", body, token } = request;
  const response = await fetch(`${API_BASE_URL}${path}`, {
    method,
    headers: {
      ...(body instanceof FormData || body === undefined ? {} : { "Content-Type": "application/json" }),
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: encodeBody(body),
    cache: "no-store",
  });

  if (!response.ok) {
    const problem = (await response.json().catch(() => null)) as ProblemDetail | null;
    throw new ApiError(problem ?? { status: response.status, detail: "Request failed" });
  }
  return readBody<T>(response);
}
