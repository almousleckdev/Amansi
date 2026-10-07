import type { ProblemDetail } from "./problem-detail";

export class ApiError extends Error {
  readonly status: number;
  readonly code?: string;
  readonly traceId?: string;

  private static validStatus(status: unknown): number {
    return typeof status === "number" && Number.isInteger(status) && status >= 400 && status <= 599 ? status : 500;
  }

  constructor(problem: ProblemDetail) {
    super(problem.detail ?? problem.title ?? "Request failed");
    this.name = "ApiError";
    this.status = ApiError.validStatus(problem.status);
    this.code = problem.code;
    this.traceId = problem.traceId;
  }
}
