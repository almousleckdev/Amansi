import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { OptionGroupsEditor } from "./option-groups-editor";
import { buildOptionGroup } from "./menu-fixtures";
import { clientFetch } from "@/lib/api/client";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("@/components/providers/auth-provider", () => ({ useAuth: () => ({ can: () => true }) }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const mockedFetch = vi.mocked(clientFetch);

function renderEditor(groups = [] as ReturnType<typeof buildOptionGroup>[]) {
  const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false }, mutations: { retry: false } } });
  return render(
    <QueryClientProvider client={queryClient}>
      <OptionGroupsEditor productId="p-1" groups={groups} />
    </QueryClientProvider>,
  );
}

function openNewForm() {
  fireEvent.click(screen.getByRole("button", { name: "Add a choice" }));
}

function lastBody() {
  const call = mockedFetch.mock.calls.at(-1);
  return (call?.[1] as { body: Record<string, unknown>; method: string }).body;
}

beforeEach(() => {
  mockedFetch.mockReset();
  mockedFetch.mockResolvedValue(undefined);
});

describe("OptionGroupsEditor", () => {
  it("explains what to do when a product has no choices", () => {
    renderEditor();

    expect(screen.getByText(/No choices yet/)).toBeInTheDocument();
  });

  it("lists the existing choices as they will look to the customer", () => {
    renderEditor([buildOptionGroup()]);

    expect(screen.getByText("Size")).toBeInTheDocument();
    expect(screen.getByText("Required")).toBeInTheDocument();
    expect(screen.getByText("Choose 1")).toBeInTheDocument();
    expect(screen.getByText("Included")).toBeInTheDocument();
  });

  it("offers examples to start from and fills the form when one is picked", () => {
    renderEditor();
    openNewForm();

    fireEvent.click(screen.getByRole("button", { name: /Extras/ }));

    expect(screen.getByLabelText("Name of the choice")).toHaveValue("Extras");
    expect(screen.getByRole("radio", { name: /^Several/ })).toBeChecked();
    expect(screen.getByRole("radio", { name: /^No, optional/ })).toBeChecked();
    expect(screen.getAllByLabelText("Option name").map((input) => (input as HTMLInputElement).value)).toEqual([
      "Extra cheese",
      "Fried egg",
      "Extra sauce",
    ]);
  });

  it("does not offer examples when editing an existing choice", () => {
    renderEditor([buildOptionGroup()]);

    fireEvent.click(screen.getByRole("button", { name: /Edit/ }));

    expect(screen.queryByText("Start from an example")).toBeNull();
    expect(screen.getByLabelText("Name of the choice")).toHaveValue("Size");
  });

  it("updates the preview as the vendor types", () => {
    renderEditor();
    openNewForm();

    fireEvent.change(screen.getByLabelText("Name of the choice"), { target: { value: "Sauce" } });
    fireEvent.change(screen.getAllByLabelText("Option name")[0], { target: { value: "Pili pili" } });
    fireEvent.change(screen.getAllByLabelText("Extra price in FCFA")[0], { target: { value: "150" } });

    const preview = screen.getByText("What your customer will see").parentElement as HTMLElement;
    expect(within(preview).getByText("Sauce")).toBeInTheDocument();
    expect(within(preview).getByText("Pili pili")).toBeInTheDocument();
    expect(within(preview).getByText(/\+ 150 FCFA/)).toBeInTheDocument();
  });

  it("sends a required single choice as exactly one", async () => {
    renderEditor();
    openNewForm();
    fireEvent.click(screen.getByRole("button", { name: /Size/ }));

    fireEvent.click(screen.getByRole("button", { name: "Save choice" }));

    await waitFor(() => expect(mockedFetch).toHaveBeenCalled());
    expect(mockedFetch.mock.calls.at(-1)?.[0]).toBe("/api/menu/products/p-1/option-groups");
    expect(lastBody()).toMatchObject({ name: "Size", required: true, minSelections: 1, maxSelections: 1 });
  });

  it("sends an optional single choice as none or one", async () => {
    renderEditor();
    openNewForm();
    fireEvent.click(screen.getByRole("button", { name: /Spice level/ }));

    fireEvent.click(screen.getByRole("button", { name: "Save choice" }));

    await waitFor(() => expect(mockedFetch).toHaveBeenCalled());
    expect(lastBody()).toMatchObject({ required: false, minSelections: 0, maxSelections: 1 });
  });

  it("sends an optional choice of several as none up to the maximum", async () => {
    renderEditor();
    openNewForm();
    fireEvent.click(screen.getByRole("button", { name: /Extras/ }));

    fireEvent.click(screen.getByRole("button", { name: "Save choice" }));

    await waitFor(() => expect(mockedFetch).toHaveBeenCalled());
    expect(lastBody()).toMatchObject({ required: false, minSelections: 0, maxSelections: 3 });
  });

  it("sends the extra price of each option in whole FCFA", async () => {
    renderEditor();
    openNewForm();
    fireEvent.click(screen.getByRole("button", { name: /Size/ }));

    fireEvent.click(screen.getByRole("button", { name: "Save choice" }));

    await waitFor(() => expect(mockedFetch).toHaveBeenCalled());
    const options = lastBody().options as { name: string; priceDelta: { amountMinorUnits: number; currency: string } }[];
    expect(options.map((option) => [option.name, option.priceDelta.amountMinorUnits, option.priceDelta.currency])).toEqual([
      ["Small", 0, "XOF"],
      ["Medium", 500, "XOF"],
      ["Large", 1000, "XOF"],
    ]);
  });

  it("switching to several asks for at least two choices", async () => {
    renderEditor();
    openNewForm();
    fireEvent.click(screen.getByRole("button", { name: /Size/ }));

    fireEvent.click(screen.getByRole("radio", { name: /^Several/ }));

    expect(screen.getByLabelText("At most")).toHaveValue("2");
  });

  it("does not save a choice without a name and says why", async () => {
    renderEditor();
    openNewForm();

    fireEvent.click(screen.getByRole("button", { name: "Save choice" }));

    expect(await screen.findByText("Group name is required")).toBeInTheDocument();
    expect(mockedFetch).not.toHaveBeenCalled();
  });

  it("edits an existing choice with a PUT to that group", async () => {
    renderEditor([buildOptionGroup()]);
    fireEvent.click(screen.getByRole("button", { name: /Edit/ }));
    fireEvent.change(screen.getByLabelText("Name of the choice"), { target: { value: "Portion" } });

    fireEvent.click(screen.getByRole("button", { name: "Save choice" }));

    await waitFor(() => expect(mockedFetch).toHaveBeenCalled());
    expect(mockedFetch.mock.calls.at(-1)?.[0]).toBe("/api/menu/products/p-1/option-groups/g-1");
    expect((mockedFetch.mock.calls.at(-1)?.[1] as { method: string }).method).toBe("PUT");
    expect(lastBody()).toMatchObject({ name: "Portion" });
  });

  it("asks before removing a choice", async () => {
    renderEditor([buildOptionGroup()]);

    fireEvent.click(screen.getByRole("button", { name: "Remove Size" }));
    expect(await screen.findByText("Remove this choice?")).toBeInTheDocument();
    expect(mockedFetch).not.toHaveBeenCalled();

    fireEvent.click(screen.getByRole("button", { name: "Remove" }));

    await waitFor(() => expect(mockedFetch).toHaveBeenCalled());
    expect(mockedFetch.mock.calls.at(-1)?.[0]).toBe("/api/menu/products/p-1/option-groups/g-1");
  });
});
