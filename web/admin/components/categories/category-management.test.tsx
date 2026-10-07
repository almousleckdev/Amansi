import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import type { ReactNode } from "react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { clientFetch } from "@/lib/api/client";
import type { ManagedCategory } from "@/lib/categories/managed-category";
import { CategoryManagement } from "./category-management";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn(), clientUpload: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
vi.mock("@/components/providers/auth-provider", () => ({ useAuth: () => ({ can: () => true }) }));
vi.mock("@/components/ui/dropdown-menu", () => ({
  DropdownMenu: ({ children }: { children: ReactNode }) => <div>{children}</div>,
  DropdownMenuTrigger: ({ children }: { children: ReactNode }) => <>{children}</>,
  DropdownMenuContent: ({ children }: { children: ReactNode }) => <div>{children}</div>,
  DropdownMenuSeparator: () => <hr />,
  DropdownMenuItem: ({ children, onSelect, disabled }: { children: ReactNode; onSelect?: () => void; disabled?: boolean }) => (
    <button role="menuitem" disabled={disabled} onClick={onSelect}>
      {children}
    </button>
  ),
}));

const fetchJson = vi.mocked(clientFetch);

function category(overrides: Partial<ManagedCategory> & Pick<ManagedCategory, "id" | "name">): ManagedCategory {
  return {
    parentId: null,
    slug: overrides.name.toLowerCase(),
    description: null,
    iconUrl: null,
    imageUrl: null,
    displayOrder: 1,
    status: "ACTIVE",
    depth: 0,
    childCount: 0,
    directBusinessCount: 0,
    totalBusinessCount: 0,
    ...overrides,
  } as ManagedCategory;
}

const CATEGORIES = [
  category({ id: "food", name: "Food", childCount: 2, totalBusinessCount: 5 }),
  category({ id: "pizza", name: "Pizza", parentId: "food", depth: 1, displayOrder: 1, directBusinessCount: 3, totalBusinessCount: 3 }),
  category({ id: "burgers", name: "Burgers", parentId: "food", depth: 1, displayOrder: 2, status: "DEPRECATED" }),
  category({ id: "coffee", name: "Coffee", displayOrder: 2 }),
];

beforeEach(() => {
  fetchJson.mockReset().mockImplementation(async (path: string, options?: { method?: string }) => {
    if (path === "/api/admin-categories" && options?.method === undefined) return CATEGORIES as never;
    return undefined as never;
  });
});

function renderPage() {
  render(
    <QueryClientProvider client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}>
      <CategoryManagement />
    </QueryClientProvider>,
  );
}

describe("CategoryManagement", () => {
  it("shows the hierarchy with subcategories under their parent and business counts", async () => {
    renderPage();

    const tree = await screen.findByRole("tree", { name: "Category hierarchy" });
    const rows = within(tree).getAllByRole("treeitem");
    expect(rows.map((row) => row.getAttribute("aria-level"))).toEqual(["1", "2", "2", "1"]);
    expect(within(rows[0]).getByText("5 businesses (0 direct)")).toBeInTheDocument();
    expect(within(rows[1]).getByText("3 businesses")).toBeInTheDocument();
  });

  it("collapses a parent to hide its subcategories", async () => {
    renderPage();
    await screen.findByRole("tree");

    fireEvent.click(screen.getByRole("button", { name: "Collapse Food" }));

    expect(screen.queryByText("Pizza")).not.toBeInTheDocument();
    expect(screen.getByText("Coffee")).toBeInTheDocument();
  });

  it("keeps the parent of a search match visible", async () => {
    renderPage();
    await screen.findByRole("tree");

    fireEvent.change(screen.getByLabelText("Search categories"), { target: { value: "pizza" } });

    expect(screen.getByText("Food")).toBeInTheDocument();
    expect(screen.getByText("Pizza")).toBeInTheDocument();
    expect(screen.queryByText("Coffee")).not.toBeInTheDocument();
  });

  it("sends the full sibling order when a category is moved", async () => {
    renderPage();
    await screen.findByRole("tree");

    const coffeeRow = screen.getByText("Coffee").closest('[role="treeitem"]') as HTMLElement;
    fireEvent.click(within(coffeeRow).getByRole("menuitem", { name: "Move up" }));

    await waitFor(() =>
      expect(fetchJson).toHaveBeenCalledWith("/api/admin-categories/order", {
        method: "PUT",
        body: { parentId: null, orderedIds: ["coffee", "food"] },
      }),
    );
  });
});
