import { describe, expect, it } from "vitest";
import { feedbackProblem } from "./queries";

describe("feedbackProblem", () => {
  it("asks for a rating on a review and a message on anything else", () => {
    expect(feedbackProblem({ kind: "REVIEW", rating: null, message: "" })).toBe("Choose a rating.");
    expect(feedbackProblem({ kind: "REVIEW", rating: 4, message: "" })).toBeNull();
    expect(feedbackProblem({ kind: "ISSUE", rating: null, message: "  " })).toBe("Describe the problem or the idea.");
    expect(feedbackProblem({ kind: "IMPROVEMENT", rating: null, message: "Print tickets" })).toBeNull();
  });
});
