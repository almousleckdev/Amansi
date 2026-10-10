import "server-only";
import { env } from "@/lib/config/env";
import { clearSessionCookies, getAccessToken, getRefreshToken, setSessionCookies } from "@/lib/auth/session";
import { ApiError } from "@/types/api-error";
import { type ProblemDetail } from "@/types/problem-detail";

type ApiRequestOptions = Omit<RequestInit, "body"> & { body?: unknown; refreshOnUnauthorized?: boolean };

function encodeBody(body: unknown): BodyInit | undefined {
  if (body === undefined) return undefined;
  return body instanceof FormData ? body : JSON.stringify(body);
}

async function rawFetch(path: string, accessToken: string | undefined, options: ApiRequestOptions) {
  const fetchOptions = { ...options };
  delete fetchOptions.refreshOnUnauthorized;
  return fetch(`${env.NEXT_PUBLIC_API_BASE_URL}${path}`, {
    ...fetchOptions,
    headers: {
      ...(options.body instanceof FormData ? {} : { "Content-Type": "application/json" }),
      ...(accessToken ? { Authorization: `Bearer ${accessToken}` } : {}),
      ...options.headers,
    },
    body: encodeBody(options.body),
    cache: "no-store",
  });
}

async function toApiError(response: Response): Promise<ApiError> {
  const problem = (await response.json().catch(() => null)) as ProblemDetail | null;
  return new ApiError(problem ?? { status: response.status, detail: "Request failed" });
}

async function parseBody<T>(response: Response): Promise<T> {
  const text = await response.text();
  return (text.length > 0 ? JSON.parse(text) : undefined) as T;
}

export async function refreshAccessToken(): Promise<string | undefined> {
  const refreshToken = await getRefreshToken();
  if (!refreshToken) return undefined;

  const response = await rawFetch("/api/v1/admin/auth/refresh", undefined, {
    method: "POST",
    body: { refreshToken },
  });

  if (!response.ok) {
    await clearSessionCookies();
    return undefined;
  }

  const tokens = (await response.json()) as { accessToken: string; refreshToken: string };
  await setSessionCookies(tokens);
  return tokens.accessToken;
}

export async function apiFetchPublic<T>(path: string, options: ApiRequestOptions = {}): Promise<T> {
  const response = await rawFetch(path, undefined, options);
  if (!response.ok) throw await toApiError(response);
  return parseBody<T>(response);
}

export async function apiFetch<T>(path: string, options: ApiRequestOptions = {}): Promise<T> {
  let accessToken = await getAccessToken();
  let response = await rawFetch(path, accessToken, options);

  if (response.status === 401 && accessToken && options.refreshOnUnauthorized !== false) {
    accessToken = await refreshAccessToken();
    if (accessToken) {
      response = await rawFetch(path, accessToken, options);
    }
  }

  if (!response.ok) throw await toApiError(response);
  return parseBody<T>(response);
}
