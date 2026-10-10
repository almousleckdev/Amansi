import { ApiError } from "./api-error";
import type { ProblemDetail } from "./problem-detail";

type ClientRequest = {
  method?: "GET" | "POST" | "PUT";
  body?: unknown;
};

export async function clientFetch<T>(path: string, request: ClientRequest = {}): Promise<T> {
  const { method = request.body === undefined ? "GET" : "POST", body } = request;
  const response = await fetch(path, {
    method,
    headers: body === undefined || body instanceof FormData ? undefined : { "Content-Type": "application/json" },
    body: body === undefined ? undefined : body instanceof FormData ? body : JSON.stringify(body),
    credentials: "same-origin",
  });

  if (!response.ok) {
    const problem = (await response.json().catch(() => null)) as ProblemDetail | null;
    throw new ApiError(problem ?? { status: response.status, detail: "Request failed" });
  }
  const text = await response.text();
  return (text.length > 0 ? JSON.parse(text) : undefined) as T;
}
