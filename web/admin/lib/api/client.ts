import { ApiError } from "@/types/api-error";
import { type ProblemDetail } from "@/types/problem-detail";

type ClientRequestOptions = Omit<RequestInit, "body"> & { body?: unknown };

export async function clientFetch<T>(path: string, options: ClientRequestOptions = {}): Promise<T> {
  const response = await fetch(path, {
    ...options,
    headers: {
      "Content-Type": "application/json",
      ...options.headers,
    },
    body: options.body !== undefined ? JSON.stringify(options.body) : undefined,
    credentials: "same-origin",
  });

  if (!response.ok) {
    const problem = (await response.json().catch(() => null)) as ProblemDetail | null;
    throw new ApiError(problem ?? { status: response.status, detail: "Request failed" });
  }

  const text = await response.text();
  return (text.length > 0 ? JSON.parse(text) : undefined) as T;
}

export async function clientUpload<T>(path: string, body: FormData, method: "POST" | "PUT" = "POST"): Promise<T> {
  const response = await fetch(path, { method, body, credentials: "same-origin" });

  if (!response.ok) {
    const problem = (await response.json().catch(() => null)) as ProblemDetail | null;
    throw new ApiError(problem ?? { status: response.status, detail: "Request failed" });
  }

  const text = await response.text();
  return (text.length > 0 ? JSON.parse(text) : undefined) as T;
}
