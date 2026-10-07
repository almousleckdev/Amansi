import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { ProductCategoryDialog } from "./product-category-dialog";
import { clientFetch, clientUpload } from "@/lib/api/client";
import type { ProductCategory } from "@/lib/product-categories/product-category";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn(), clientUpload: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const upload = vi.mocked(clientUpload);
const fetchJson = vi.mocked(clientFetch);

beforeEach(() => {
  upload.mockReset().mockResolvedValue(undefined);
  fetchJson.mockReset().mockResolvedValue(undefined);
  URL.createObjectURL = vi.fn(() => "blob:preview");
  URL.revokeObjectURL = vi.fn();
});

function renderDialog(category: ProductCategory | null) {
  const client = new QueryClient();
  render(
    <QueryClientProvider client={client}>
      <ProductCategoryDialog category={category} nextDisplayOrder={4} onClose={() => {}} />
    </QueryClientProvider>,
  );
}

function chooseLogo(file: File) {
  fireEvent.change(document.getElementById("category-logo") as HTMLInputElement, { target: { files: [file] } });
}

const EXISTING: ProductCategory = { id: "c1", name: "Malian", displayOrder: 1, status: "ACTIVE", logoUrl: "https://files.example/m.png" };

describe("ProductCategoryDialog", () => {
  it("will not create a category without a logo", async () => {
    renderDialog(null);

    fireEvent.change(screen.getByLabelText("Name"), { target: { value: "Ivorian" } });
    fireEvent.click(screen.getByRole("button", { name: "Create" }));

    expect(await screen.findByText("Choose a logo.")).toBeInTheDocument();
    expect(upload).not.toHaveBeenCalled();
  });

  it("refuses a logo that is not an image", async () => {
    renderDialog(null);

    chooseLogo(new File(["x"], "doc.pdf", { type: "application/pdf" }));

    expect(await screen.findByText("The logo must be a JPG, PNG or WebP image.")).toBeInTheDocument();
  });

  it("uploads the logo with the name and position when creating", async () => {
    renderDialog(null);

    chooseLogo(new File(["x"], "logo.png", { type: "image/png" }));
    fireEvent.change(screen.getByLabelText("Name"), { target: { value: "Ivorian" } });
    fireEvent.click(screen.getByRole("button", { name: "Create" }));

    await waitFor(() => expect(upload).toHaveBeenCalledTimes(1));
    const [path, form] = upload.mock.calls[0] as [string, FormData];
    expect(path).toBe("/api/admin-product-categories");
    expect(form.get("name")).toBe("Ivorian");
    expect(form.get("displayOrder")).toBe("4");
    expect((form.get("logo") as File).name).toBe("logo.png");
  });

  it("keeps the existing logo when editing without choosing a new one", async () => {
    renderDialog(EXISTING);

    fireEvent.change(screen.getByLabelText("Name"), { target: { value: "Malian food" } });
    fireEvent.click(screen.getByRole("button", { name: "Save" }));

    await waitFor(() => expect(fetchJson).toHaveBeenCalled());
    expect(upload).not.toHaveBeenCalled();
  });

  it("replaces the logo when a new one is chosen while editing", async () => {
    renderDialog(EXISTING);

    chooseLogo(new File(["x"], "new.png", { type: "image/png" }));
    fireEvent.click(screen.getByRole("button", { name: "Save" }));

    await waitFor(() => expect(upload).toHaveBeenCalledTimes(1));
    expect(upload.mock.calls[0][0]).toBe("/api/admin-product-categories/c1/logo");
    expect(upload.mock.calls[0][2]).toBe("PUT");
  });

  it("requires a logo for an older category that never had one", async () => {
    renderDialog({ ...EXISTING, logoUrl: null });

    fireEvent.click(screen.getByRole("button", { name: "Save" }));

    expect(await screen.findByText("Choose a logo.")).toBeInTheDocument();
    expect(upload).not.toHaveBeenCalled();
  });
});
