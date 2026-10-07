import type { FeedbackAuthorType } from "./feedback-author-type";
import type { FeedbackKind } from "./feedback-kind";
import type { FeedbackTopic } from "./feedback-topic";
import type { FeedbackStatus } from "./feedback-status";

export type PlatformFeedback = {
  id: string;
  authorType: FeedbackAuthorType;
  authorLabel: string;
  kind: FeedbackKind;
  topic: FeedbackTopic;
  rating: number | null;
  message: string | null;
  status: FeedbackStatus;
  createdAt: string;
  resolvedAt: string | null;
  resolutionNote: string | null;
};
