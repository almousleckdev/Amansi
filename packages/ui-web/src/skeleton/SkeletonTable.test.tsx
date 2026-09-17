import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { SkeletonTable } from "./SkeletonTable";

describe("SkeletonTable", () => {
  it("renders the requested number of rows and columns", () => {
    render(<SkeletonTable rows={4} columns={3} />);

    const cells = screen.getAllByTestId("skeleton-table-cell");
    expect(cells).toHaveLength(12);
  });
});
