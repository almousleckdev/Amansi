import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { VendorApplication } from "@/lib/application/vendor-application";
import { ResubmitApplicationForm } from "./resubmit-application-form";

const push = vi.fn();
const refresh = vi.fn();

vi.mock("next/navigation", () => ({ useRouter: () => ({ push, refresh }) }));
vi.mock("next/image", () => ({
  // eslint-disable-next-line @next/next/no-img-element
  default: (props: { alt: string }) => <img alt={props.alt} />,
}));
vi.mock("@/lib/api/client", () => ({
  clientFetch: vi.fn().mockResolvedValue([
    { id: "cat-1", name: "Food & Dining", slug: "food", description: null, iconUrl: null, imageUrl: null, businessTypes: ["RESTAURANT"], children: [] },
  ]),
}));

const APPLICATION: VendorApplication = {
  status: "REJECTED",
  rejectionReason: "Please add your logo",
  canResubmit: true,
  resubmissionCount: 0,
  legalName: "Naddina SARL",
  displayName: "Naddina Grill",
  businessPhoneNumber: "+22370001111",
  businessEmail: "owner@amansigrill.ml",
  businessType: "RESTAURANT",
  primaryCategoryId: "cat-1",
  additionalCategoryIds: [],
  certificateUrl: "https://files.example/cert.pdf",
  logoUrl: null,
  ownerFullName: "Ibrahim Traore",
  ownerIdDocumentType: "PASSPORT",
  ownerIdFrontUrl: "https://files.example/front.jpg",
  ownerIdBackUrl: "https://files.example/back.jpg",
};

function renderForm() {
  render(
    <QueryClientProvider client={new QueryClient()}>
      <ResubmitApplicationForm application={APPLICATION} />
    </QueryClientProvider>,
  );
}

describe("ResubmitApplicationForm", () => {
  const fetchMock = vi.fn();

  beforeEach(() => {
    push.mockReset();
    refresh.mockReset();
    fetchMock.mockReset();
    vi.stubGlobal("fetch", fetchMock);
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it("starts with the details that were submitted and links the documents on record", () => {
    renderForm();

    expect(screen.getByLabelText("Display name")).toHaveValue("Naddina Grill");
    expect(screen.getByLabelText("Owner full name")).toHaveValue("Ibrahim Traore");
    expect(screen.getAllByText("View the file on record")).toHaveLength(3);
    expect(screen.getByText("No file on record. Please upload one.")).toBeInTheDocument();
  });

  it("sends the corrected details to the server and goes to the waiting page", async () => {
    fetchMock.mockResolvedValue(new Response(null, { status: 204 }));
    renderForm();

    fireEvent.change(screen.getByLabelText("Display name"), { target: { value: "Naddina Grill Hamdallaye" } });
    fireEvent.click(screen.getByRole("button", { name: "Resubmit application" }));

    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    const [url, init] = fetchMock.mock.calls[0] as [string, RequestInit];
    expect(url).toBe("/api/vendor/application");
    expect(init.method).toBe("PUT");
    const body = init.body as FormData;
    expect(body.get("displayName")).toBe("Naddina Grill Hamdallaye");
    expect(body.get("primaryCategoryId")).toBe("cat-1");
    expect(body.has("certificate")).toBe(false);
    await waitFor(() => expect(push).toHaveBeenCalledWith("/waiting"));
  });

  it("shows the server's reason and stays on the page when the resubmission is refused", async () => {
    fetchMock.mockResolvedValue(
      new Response(JSON.stringify({ detail: "The application cannot be changed." }), {
        status: 422,
        headers: { "Content-Type": "application/json" },
      }),
    );
    renderForm();

    fireEvent.click(screen.getByRole("button", { name: "Resubmit application" }));

    expect(await screen.findByText("The application cannot be changed.")).toBeInTheDocument();
    expect(push).not.toHaveBeenCalled();
  });

  it("does not send anything while a required detail is blank", async () => {
    renderForm();

    fireEvent.change(screen.getByLabelText("Display name"), { target: { value: "" } });
    fireEvent.click(screen.getByRole("button", { name: "Resubmit application" }));

    expect(await screen.findByText("Display name is required")).toBeInTheDocument();
    expect(fetchMock).not.toHaveBeenCalled();
  });
});
