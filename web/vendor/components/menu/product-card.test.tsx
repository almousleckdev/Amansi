import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { ProductCard } from "./product-card";
import type { Product } from "@/lib/menu/product";

function buildProduct(overrides: Partial<Product> = {}): Product {
  return {
    id: "product-1",
    name: "Riz gras",
    categoryId: "category-1",
    basePrice: { amountMinorUnits: 2500, currency: "XOF" },
    status: "ACTIVE",
    images: [{ url: "https://files.example/riz.jpg" }, { url: "https://files.example/riz-2.jpg" }],
    optionGroups: [{}, {}],
    ...overrides,
  } as unknown as Product;
}

function renderCard(product: Product, canUpdate = true) {
  const handlers = { onView: vi.fn(), onEdit: vi.fn(), onToggle: vi.fn() };
  render(<ProductCard product={product} categoryName="Mains" canUpdate={canUpdate} {...handlers} />);
  return handlers;
}

describe("ProductCard", () => {
  it("shows the name, price, category, choices, photo count and availability", () => {
    renderCard(buildProduct());

    expect(screen.getByText("Riz gras")).toBeInTheDocument();
    expect(screen.getByText("Mains · 2 choices")).toBeInTheDocument();
    expect(screen.getByText("Available")).toBeInTheDocument();
    expect(screen.getByText("2")).toBeInTheDocument();
  });

  it("opens the product when the card is clicked", () => {
    const handlers = renderCard(buildProduct());

    fireEvent.click(screen.getByRole("button", { name: "View Riz gras" }));

    expect(handlers.onView).toHaveBeenCalledWith(expect.objectContaining({ id: "product-1" }));
  });

  it("offers to enable a disabled product and to edit it", () => {
    const handlers = renderCard(buildProduct({ status: "INACTIVE" }));

    expect(screen.getByText("Disabled")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Enable" }));
    fireEvent.click(screen.getByRole("button", { name: "Edit" }));

    expect(handlers.onToggle).toHaveBeenCalledTimes(1);
    expect(handlers.onEdit).toHaveBeenCalledTimes(1);
  });

  it("hides edit and toggle from staff who cannot change the menu", () => {
    renderCard(buildProduct(), false);

    expect(screen.queryByRole("button", { name: "Edit" })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Disable" })).not.toBeInTheDocument();
  });
});
