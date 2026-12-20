import type { FeedbackKind } from "./feedback-kind";
import type { FeedbackTopic } from "./feedback-topic";

export const FEEDBACK_KIND_CHOICES: { value: FeedbackKind; label: string; hint: string }[] = [
  { value: "ISSUE", label: "Report a problem", hint: "Something is broken or went wrong." },
  { value: "IMPROVEMENT", label: "Suggest an improvement", hint: "Something that would make Naddina better for you." },
  { value: "REVIEW", label: "Rate Naddina", hint: "Tell us how the platform works for your restaurant." },
];

export const FEEDBACK_TOPIC_LABELS: Record<FeedbackTopic, string> = {
  APP: "The panel",
  ORDERS: "Orders",
  DELIVERY: "Delivery",
  PAYMENTS: "Payments and subscription",
  ACCOUNT: "My account",
  OTHER: "Something else",
};

export const FEEDBACK_TOPICS = Object.keys(FEEDBACK_TOPIC_LABELS) as FeedbackTopic[];
