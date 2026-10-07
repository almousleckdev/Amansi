import { describe, expect, it } from "vitest";
import { reviewsPath } from "./queries";

describe("reviewsPath", () => {
  it("asks for the first page of every review by default", () => {
    expect(reviewsPath({ rating: "ALL", answered: "ALL", page: 0 })).toBe("/api/reviews?page=0&size=10");
  });

  it("adds the rating and the reply filter only when they are chosen", () => {
    expect(reviewsPath({ rating: "1", answered: "false", page: 2 })).toBe("/api/reviews?page=2&size=10&rating=1&answered=false");
  });
});
