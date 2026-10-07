import type { DateRange } from "@/lib/filters/date-range";

export type ReviewsQuery = {
  visibility: string;
  rating: string;
  search: string;
  reportedOnly: boolean;
  riderOnly: boolean;
  range: DateRange;
  page: number;
};
