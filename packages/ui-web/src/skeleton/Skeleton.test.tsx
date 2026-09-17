import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { Skeleton } from "./Skeleton";

describe("Skeleton", () => {
  it("renders a presentation element hidden from assistive technology", () => {
    render(<Skeleton />);

    const element = screen.getByRole("presentation", { hidden: true });
    expect(element).toBeInTheDocument();
  });

  it("applies the given width and height as inline styles", () => {
    render(<Skeleton width={200} height={40} />);

    const element = screen.getByRole("presentation", { hidden: true });
    expect(element).toHaveStyle({ width: "200px", height: "40px" });
  });

  it("applies a fully rounded radius when circle is true", () => {
    render(<Skeleton circle />);

    const element = screen.getByRole("presentation", { hidden: true });
    expect(element).toHaveStyle({ borderRadius: "9999px" });
  });

  it("includes the reduced-motion opt-out class", () => {
    render(<Skeleton />);

    const element = screen.getByRole("presentation", { hidden: true });
    expect(element.className).toContain("motion-reduce:animate-none");
  });
});
