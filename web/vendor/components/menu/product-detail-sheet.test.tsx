import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { ProductDetailSheet } from "./product-detail-sheet";
import { buildImages, buildOptionGroup, buildProduct } from "./menu-fixtures";

function renderSheet(overrides: Partial<React.ComponentProps<typeof ProductDetailSheet>> = {}) {
  const onEdit = vi.fn();
  const onClose = vi.fn();
  render(
    <ProductDetailSheet
      product={buildProduct({ images: buildImages(6) })}
      categoryName="Grillades"
      canEdit
      onEdit={onEdit}
      onClose={onClose}
      {...overrides}
    />,
  );
  return { onEdit, onClose };
}

describe("ProductDetailSheet", () => {
  it("renders nothing without a product", () => {
    renderSheet({ product: null });

    expect(screen.queryByRole("dialog")).toBeNull();
  });

  it("shows the name, category, price, status and description", () => {
    renderSheet();

    expect(screen.getByText("Poulet braisé")).toBeInTheDocument();
    expect(screen.getByText("Grillades")).toBeInTheDocument();
    expect(screen.getByText(/4\s?500 FCFA/)).toBeInTheDocument();
    expect(screen.getByText("Available")).toBeInTheDocument();
    expect(screen.getByText("Grillé au charbon")).toBeInTheDocument();
  });

  it("shows every one of the six images", () => {
    renderSheet();

    expect(screen.getAllByRole("button", { name: /Show image/ })).toHaveLength(6);
  });

  it("says a disabled product is disabled", () => {
    renderSheet({ product: buildProduct({ status: "INACTIVE" }) });

    expect(screen.getByText("Disabled")).toBeInTheDocument();
  });

  it("lists each choice with its rule, whether it is required and the price of each option", () => {
    renderSheet({
      product: buildProduct({
        optionGroups: [
          buildOptionGroup(),
          buildOptionGroup({
            id: "g-2",
            name: "Extras",
            required: false,
            minSelections: 0,
            maxSelections: 3,
            options: [{ id: "o-3", name: "Egg", priceDelta: { amountMinorUnits: 250, currency: "XOF" }, displayOrder: 0 }],
          }),
        ],
      }),
    });

    expect(screen.getByText("Size")).toBeInTheDocument();
    expect(screen.getByText("Required")).toBeInTheDocument();
    expect(screen.getByText("Choose 1")).toBeInTheDocument();
    expect(screen.getByText("Small")).toBeInTheDocument();
    expect(screen.getByText(/\+ 1\s?000 FCFA/)).toBeInTheDocument();
    expect(screen.getByText("Extras")).toBeInTheDocument();
    expect(screen.getByText("Optional")).toBeInTheDocument();
    expect(screen.getByText("Choose up to 3")).toBeInTheDocument();
    expect(screen.getByText(/\+ 250 FCFA/)).toBeInTheDocument();
  });

  it("says an option without extra price is included", () => {
    renderSheet({ product: buildProduct({ optionGroups: [buildOptionGroup()] }) });

    expect(screen.getAllByText("Included")).toHaveLength(1);
  });

  it("says when a product has no choices", () => {
    renderSheet();

    expect(screen.getByText("No choices. Customers order it as it is.")).toBeInTheDocument();
  });

  it("offers to edit only to someone who can", () => {
    const { onEdit } = renderSheet();
    fireEvent.click(screen.getByRole("button", { name: "Edit product" }));
    expect(onEdit).toHaveBeenCalledTimes(1);
  });

  it("hides the edit button from someone who cannot edit", () => {
    renderSheet({ canEdit: false });

    expect(screen.queryByRole("button", { name: "Edit product" })).toBeNull();
  });
});
