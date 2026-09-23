import { NextResponse } from "next/server";
import { ApiError } from "@/types/api";

export function apiErrorResponse(error: unknown): NextResponse {
  if (error instanceof ApiError) {
    return NextResponse.json(
      { message: error.message, code: error.code, traceId: error.traceId },
      { status: error.status },
    );
  }
  return NextResponse.json({ message: "Something went wrong. Please try again." }, { status: 500 });
}
