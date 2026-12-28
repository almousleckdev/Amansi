import { ApiError } from "@/types/api-error";
import { type ProblemDetail } from "@/types/problem-detail";

export async function uploadChatFile<Result>(path: string, file: File, fields: Record<string, string> = {}): Promise<Result> {
  const form = new FormData();
  form.append("file", file);
  Object.entries(fields).forEach(([name, value]) => form.append(name, value));
  const response = await fetch(path, { method: "POST", body: form, credentials: "same-origin" });
  if (!response.ok) {
    const problem = (await response.json().catch(() => null)) as ProblemDetail | null;
    throw new ApiError(problem ?? { status: response.status, detail: "Request failed" });
  }
  return (await response.json()) as Result;
}
