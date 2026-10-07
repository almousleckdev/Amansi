import type { DateRange } from "@/lib/filters/date-range";
import type { FeedbackAuthorType } from "./feedback-author-type";
import type { FeedbackKind } from "./feedback-kind";
import type { FeedbackStatus } from "./feedback-status";
import type { FeedbackTopic } from "./feedback-topic";

export type FeedbackQuery = {
  kinds: FeedbackKind[];
  authorType: FeedbackAuthorType | "ALL";
  status: FeedbackStatus | "ALL";
  topic: FeedbackTopic | "ALL";
  rating: string;
  search: string;
  range: DateRange;
  page: number;
};
