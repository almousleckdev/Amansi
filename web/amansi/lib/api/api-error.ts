import type { ProblemDetail } from "./problem-detail";

const MIN_ERROR_STATUS = 400;
const MAX_ERROR_STATUS = 599;

export class ApiError extends Error {
  readonly status: number;
  readonly code?: string;
  readonly traceId?: string;

  constructor(problem: ProblemDetail) {
    super(problem.detail ?? problem.title ?? "Request failed");
    this.name = "ApiError";
    this.status = ApiError.validStatus(problem.status);
    this.code = problem.code;
    this.traceId = problem.traceId;
  }

  private static validStatus(status: unknown): number {
    const valid = typeof status === "number" && Number.isInteger(status) && status >= MIN_ERROR_STATUS && status <= MAX_ERROR_STATUS;
    return valid ? status : 500;
  }
}
