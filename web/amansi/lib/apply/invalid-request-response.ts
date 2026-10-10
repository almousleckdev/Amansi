import { NextResponse } from "next/server";

export function invalidRequestResponse(detail: string): NextResponse {
  return NextResponse.json({ status: 400, detail, code: "INVALID_REQUEST" }, { status: 400 });
}
