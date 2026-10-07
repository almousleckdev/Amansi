import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { clientFetch, clientUpload } from "@/lib/api/client";
import { buildCategoryTree } from "@/lib/categories/build-category-tree";
import type { ManagedCategory } from "@/lib/categories/managed-category";
import { CategoryFormDialog } from "./category-form-dialog";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn(), clientUpload: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const upload = vi.mocked(clientUpload);
const fetchJson = vi.mocked(clientFetch);

function category(id: string, parentId: string | null, name: string): ManagedCategory {
  return {
    id,
    parentId,
    name,
    slug: name.toLowerCase(),
    description: null,
    iconUrl: null,
    imageUrl: "https://files.example/banner.png",
    businessTypes: [],
    displayOrder: 1,
    status: "ACTIVE",
  } as unknown as ManagedCategory;
}

const FOOD = category("food", null, "Food");
const PIZZA = category("pizza", "food", "Pizza");
const TREE = buildCategoryTree([FOOD, PIZZA]);

beforeEach(() => {
  upload.mockReset().mockResolvedValue(undefined);
  fetchJson.mockReset().mockResolvedValue(undefined);
  URL.createObjectURL = vi.fn(() => "blob:preview");
  URL.revokeObjectURL = vi.fn();
});

function renderDialog(target: ManagedCategory | null, initialParentId: string | null = null) {
  render(
    <QueryClientProvider client={new QueryClient()}>
      <CategoryFormDialog category={target} initialParentId={initialParentId} tree={TREE} onClose={() => {}} />
    </QueryClientProvider>,
  );
}

describe("CategoryFormDialog", () => {
  it("creates a top-level category without any image", async () => {
    renderDialog(null);

    fireEvent.change(screen.getByLabelText("Name"), { target: { value: "Groceries" } });
    fireEvent.click(screen.getByRole("button", { name: "Create" }));

    await waitFor(() => expect(upload).toHaveBeenCalledTimes(1));
    const [path, form] = upload.mock.calls[0] as [string, FormData];
    expect(path).toBe("/api/admin-categories");
    expect(form.get("name")).toBe("Groceries");
    expect(form.has("parentId")).toBe(false);
    expect(form.has("icon")).toBe(false);
  });

  it("creates a subcategory under the chosen parent", async () => {
    renderDialog(null, "food");

    fireEvent.change(screen.getByLabelText("Name"), { target: { value: "Burgers" } });
    fireEvent.change(screen.getByLabelText("Description"), { target: { value: "Grilled" } });
    fireEvent.click(screen.getByRole("button", { name: "Create" }));

    await waitFor(() => expect(upload).toHaveBeenCalledTimes(1));
    const form = (upload.mock.calls[0] as [string, FormData])[1];
    expect(form.get("parentId")).toBe("food");
    expect(form.get("description")).toBe("Grilled");
  });

  it("requires a name", async () => {
    renderDialog(null);

    fireEvent.click(screen.getByRole("button", { name: "Create" }));

    expect(await screen.findByText("Name is required")).toBeInTheDocument();
    expect(upload).not.toHaveBeenCalled();
  });

  it("refuses an icon that is not an image", async () => {
    renderDialog(null);

    fireEvent.change(document.getElementById("category-icon") as HTMLInputElement, {
      target: { files: [new File(["x"], "doc.pdf", { type: "application/pdf" })] },
    });

    expect(await screen.findByText("The icon must be a JPG, PNG or WebP image.")).toBeInTheDocument();
  });

  it("saves edits through the update endpoint and leaves the images alone", async () => {
    renderDialog(PIZZA);

    fireEvent.change(screen.getByLabelText("Name"), { target: { value: "Pizzas" } });
    fireEvent.click(screen.getByRole("button", { name: "Save" }));

    await waitFor(() => expect(fetchJson).toHaveBeenCalledTimes(1));
    expect(fetchJson).toHaveBeenCalledWith("/api/admin-categories/pizza", {
      method: "PUT",
      body: { name: "Pizzas", description: null, parentId: "food" },
    });
    expect(upload).not.toHaveBeenCalled();
  });

  it("removes the existing image when asked to", async () => {
    renderDialog(PIZZA);

    fireEvent.click(screen.getByRole("button", { name: "Remove" }));
    fireEvent.click(screen.getByRole("button", { name: "Save" }));

    await waitFor(() => expect(fetchJson).toHaveBeenCalledWith("/api/admin-categories/pizza/image", { method: "DELETE" }));
  });

  it("saves the business types a category is recommended for", async () => {
    renderDialog(PIZZA);

    fireEvent.click(screen.getByRole("button", { name: "Coffee shop" }));
    fireEvent.click(screen.getByRole("button", { name: "Save" }));

    await waitFor(() =>
      expect(fetchJson).toHaveBeenCalledWith("/api/admin-categories/pizza/business-types", {
        method: "PUT",
        body: { businessTypes: ["COFFEE_SHOP"] },
      }),
    );
  });

  it("sets the business types of a new category once it exists", async () => {
    upload.mockResolvedValue({ id: "new-id" } as never);
    renderDialog(null);

    fireEvent.change(screen.getByLabelText("Name"), { target: { value: "Coffee" } });
    fireEvent.click(screen.getByRole("button", { name: "Restaurant" }));
    fireEvent.click(screen.getByRole("button", { name: "Create" }));

    await waitFor(() =>
      expect(fetchJson).toHaveBeenCalledWith("/api/admin-categories/new-id/business-types", {
        method: "PUT",
        body: { businessTypes: ["RESTAURANT"] },
      }),
    );
  });
});
