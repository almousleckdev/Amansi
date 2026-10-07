import { describe, expect, it } from "vitest";
import { EMPTY_DATE_RANGE } from "@/lib/filters/date-range";
import { feedbackPath, reportsPath, reviewsPath } from "./queries";

describe("reviewsPath", () => {
  it("asks for the first page of everything by default", () => {
    expect(reviewsPath({ visibility: "ALL", rating: "ALL", search: "", reportedOnly: false, riderOnly: false, range: EMPTY_DATE_RANGE, page: 0 })).toBe(
      "/api/reviews?page=0&size=20",
    );
  });

  it("sends only the filters that are on", () => {
    const path = reviewsPath({
      visibility: "HIDDEN",
      rating: "1",
      search: " awa ",
      reportedOnly: true,
      riderOnly: true,
      range: { from: "2026-09-01", to: "2026-09-30" },
      page: 3,
    });

    expect(path).toBe("/api/reviews?page=3&size=20&visibility=HIDDEN&rating=1&search=awa&reportedOnly=true&riderOnly=true&from=2026-09-01&to=2026-09-30");
  });
});

describe("reportsPath", () => {
  it("adds the status only when one is chosen", () => {
    expect(reportsPath("ALL", 0)).toBe("/api/review-reports?page=0&size=20");
    expect(reportsPath("OPEN", 1)).toBe("/api/review-reports?page=1&size=20&status=OPEN");
  });
});

describe("feedbackPath", () => {
  it("asks for the kinds and sends only the filters that are on", () => {
    const base = { kinds: ["ISSUE", "IMPROVEMENT"] as const, authorType: "ALL", status: "ALL", topic: "ALL", rating: "ALL", search: "", range: EMPTY_DATE_RANGE, page: 0 } as const;

    expect(feedbackPath({ ...base, kinds: [...base.kinds] })).toBe("/api/feedback?page=0&size=20&kinds=ISSUE&kinds=IMPROVEMENT");
    expect(feedbackPath({ ...base, kinds: ["REVIEW"], authorType: "DRIVER", status: "OPEN", topic: "DELIVERY", rating: "2", search: " map " })).toBe(
      "/api/feedback?page=0&size=20&kinds=REVIEW&authorType=DRIVER&status=OPEN&topic=DELIVERY&rating=2&search=map",
    );
  });
});
