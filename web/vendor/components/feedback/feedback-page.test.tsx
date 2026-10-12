import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { FeedbackPage } from "./feedback-page";
import { clientFetch } from "@/lib/api/client";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const fetchMock = vi.mocked(clientFetch);

beforeAll(() => {
  Element.prototype.hasPointerCapture ??= () => false;
  Element.prototype.setPointerCapture ??= () => {};
  Element.prototype.releasePointerCapture ??= () => {};
  Element.prototype.scrollIntoView ??= () => {};
});

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <FeedbackPage />
    </QueryClientProvider>,
  );
}

describe("FeedbackPage", () => {
  beforeEach(() => {
    fetchMock.mockReset();
    fetchMock.mockResolvedValue(undefined);
  });

  it("cannot send a problem without a description", () => {
    renderPage();

    expect(screen.getByRole("button", { name: "Send" })).toBeDisabled();
    expect(screen.getByText("Describe the problem or the idea.")).toBeInTheDocument();
  });

  it("sends a problem with its topic", async () => {
    renderPage();

    fireEvent.change(screen.getByLabelText("Tell us more"), { target: { value: "  Orders arrive twice " } });
    fireEvent.click(screen.getByRole("button", { name: "Send" }));

    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/feedback", {
        method: "POST",
        body: { kind: "ISSUE", topic: "APP", rating: null, message: "Orders arrive twice" },
      }),
    );
  });

  it("needs a rating to rate Naddina, and the comment is optional", async () => {
    renderPage();

    fireEvent.click(screen.getByRole("button", { name: /Rate Naddina/ }));
    expect(screen.getByRole("button", { name: "Send" })).toBeDisabled();
    fireEvent.click(screen.getByRole("radio", { name: "4 stars" }));
    fireEvent.click(screen.getByRole("button", { name: "Send" }));

    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/feedback", {
        method: "POST",
        body: { kind: "REVIEW", topic: "APP", rating: 4, message: null },
      }),
    );
  });

  it("clears the form after sending", async () => {
    renderPage();
    fireEvent.change(screen.getByLabelText("Tell us more"), { target: { value: "Idea" } });
    fireEvent.click(screen.getByRole("button", { name: "Send" }));

    await waitFor(() => expect(screen.getByLabelText("Tell us more")).toHaveValue(""));
  });
});
