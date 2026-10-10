import { NextResponse } from "next/server";

export function sessionExpiredResponse(): NextResponse {
  return NextResponse.json({ status: 401, detail: "SESSION_EXPIRED", code: "SESSION_EXPIRED" }, { status: 401 });
}
