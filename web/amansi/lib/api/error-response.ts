import { NextResponse } from "next/server";
import { ApiError } from "./api-error";

export function errorResponse(error: unknown): NextResponse {
  if (error instanceof ApiError) {
    return NextResponse.json(
      { status: error.status, detail: error.message, code: error.code, traceId: error.traceId },
      { status: error.status },
    );
  }
  return NextResponse.json({ status: 500, detail: "Something went wrong. Please try again." }, { status: 500 });
}
