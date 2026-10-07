import { clientFetch } from "@/lib/api/client";
import type { FeedbackKind } from "./feedback-kind";
import type { FeedbackTopic } from "./feedback-topic";

export type FeedbackSubmission = {
  kind: FeedbackKind;
  topic: FeedbackTopic;
  rating: number | null;
  message: string;
};

export const sendFeedback = ({ kind, topic, rating, message }: FeedbackSubmission) =>
  clientFetch<void>("/api/feedback", {
    method: "POST",
    body: { kind, topic, rating: kind === "REVIEW" ? rating : null, message: message.trim() === "" ? null : message.trim() },
  });

export function feedbackProblem({ kind, rating, message }: Pick<FeedbackSubmission, "kind" | "rating" | "message">): string | null {
  if (kind === "REVIEW") return rating === null ? "Choose a rating." : null;
  return message.trim() === "" ? "Describe the problem or the idea." : null;
}
