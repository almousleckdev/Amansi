import { NextResponse } from "next/server";
import { backendFetch } from "@/lib/api/backend-fetch";
import { errorResponse } from "@/lib/api/error-response";
import { invalidRequestResponse } from "@/lib/apply/invalid-request-response";
import { readJsonBody } from "@/lib/apply/read-json-body";
import { CONTACT_HONEYPOT_FIELD } from "@/lib/forms/contact-limits";
import { parseContactSubmission } from "@/lib/forms/parse-contact-submission";

export async function POST(request: Request) {
  const body = await readJsonBody(request);
  if (typeof body?.[CONTACT_HONEYPOT_FIELD] === "string" && body[CONTACT_HONEYPOT_FIELD] !== "") {
    return NextResponse.json({}, { status: 202 });
  }
  const submission = parseContactSubmission(body);
  if (!submission) return invalidRequestResponse("Name, a valid email, a subject and a message are required.");

  try {
    await backendFetch<void>("/api/v1/public/contact-messages", { method: "POST", body: submission });
    return NextResponse.json({}, { status: 202 });
  } catch (error) {
    return errorResponse(error);
  }
}
