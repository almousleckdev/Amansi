import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { SkeletonList } from "./SkeletonList";

describe("SkeletonList", () => {
  it("renders the requested number of rows", () => {
    render(<SkeletonList items={5} />);

    expect(screen.getAllByTestId("skeleton-list-row")).toHaveLength(5);
  });

  it("defaults to 3 rows when items is not given", () => {
    render(<SkeletonList />);

    expect(screen.getAllByTestId("skeleton-list-row")).toHaveLength(3);
  });
});
