import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { ProductGallery } from "./product-gallery";
import { buildImages } from "./menu-fixtures";

function mainImage() {
  return screen.getByRole("img", { name: /Poulet, image/ });
}

describe("ProductGallery", () => {
  it("says there are no images when the product has none", () => {
    render(<ProductGallery images={[]} productName="Poulet" />);

    expect(screen.getByText("No images yet")).toBeInTheDocument();
  });

  it("shows a single image without arrows or thumbnails", () => {
    render(<ProductGallery images={buildImages(1)} productName="Poulet" />);

    expect(mainImage()).toHaveAttribute("src", "https://img.test/1.png");
    expect(screen.queryByRole("button", { name: "Next image" })).toBeNull();
    expect(screen.queryByRole("button", { name: /Show image/ })).toBeNull();
  });

  it("lets all six images be seen from the thumbnails", () => {
    render(<ProductGallery images={buildImages(6)} productName="Poulet" />);

    expect(screen.getAllByRole("button", { name: /Show image/ })).toHaveLength(6);
    expect(screen.getByText("1 / 6")).toBeInTheDocument();

    for (let position = 1; position <= 6; position++) {
      fireEvent.click(screen.getByRole("button", { name: `Show image ${position}` }));
      expect(mainImage()).toHaveAttribute("src", `https://img.test/${position}.png`);
      expect(screen.getByText(`${position} / 6`)).toBeInTheDocument();
    }
  });

  it("moves with the arrows and wraps around at both ends", () => {
    render(<ProductGallery images={buildImages(3)} productName="Poulet" />);

    fireEvent.click(screen.getByRole("button", { name: "Previous image" }));
    expect(mainImage()).toHaveAttribute("src", "https://img.test/3.png");

    fireEvent.click(screen.getByRole("button", { name: "Next image" }));
    expect(mainImage()).toHaveAttribute("src", "https://img.test/1.png");

    fireEvent.click(screen.getByRole("button", { name: "Next image" }));
    expect(mainImage()).toHaveAttribute("src", "https://img.test/2.png");
  });

  it("marks the image being shown", () => {
    render(<ProductGallery images={buildImages(3)} productName="Poulet" />);
    fireEvent.click(screen.getByRole("button", { name: "Show image 2" }));

    expect(screen.getByRole("button", { name: "Show image 2" })).toHaveAttribute("aria-current", "true");
    expect(screen.getByRole("button", { name: "Show image 1" })).toHaveAttribute("aria-current", "false");
  });
});
