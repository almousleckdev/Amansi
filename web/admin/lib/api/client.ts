import { ApiError, type ProblemDetail } from "@/types/api";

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

  if (response.status === 204) return undefined as T;
  return (await response.json()) as T;
}
