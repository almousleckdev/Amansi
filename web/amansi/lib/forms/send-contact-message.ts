import { ApiError } from "@/lib/api/api-error";
import { clientFetch } from "@/lib/api/client-fetch";
import { CONTACT_HONEYPOT_FIELD } from "./contact-limits";
import type { ContactSendResult } from "./contact-send-result";
import type { ContactSubmission } from "./contact-submission";

const TOO_MANY_REQUESTS = 429;

export async function sendContactMessage(submission: ContactSubmission, honeypot: string): Promise<ContactSendResult> {
  try {
    await clientFetch<void>("/api/contact", { method: "POST", body: { ...submission, [CONTACT_HONEYPOT_FIELD]: honeypot } });
    return "sent";
  } catch (error) {
    return error instanceof ApiError && error.status === TOO_MANY_REQUESTS ? "limited" : "failed";
  }
}
