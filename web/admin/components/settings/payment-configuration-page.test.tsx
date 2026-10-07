import { render, screen } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { PaymentConfigurationPage } from "./payment-configuration-page";
import { clientFetch } from "@/lib/api/client";
import type { PaymentConfiguration } from "@/lib/settings/payment-configuration";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));

const fetchMock = vi.mocked(clientFetch);

const configured: PaymentConfiguration = {
  provider: "STRIPE",
  mode: "TEST",
  secretKeyConfigured: true,
  publishableKeyConfigured: true,
  webhookSecretConfigured: false,
  webhookPath: "/api/v1/payments/webhooks/stripe",
  currency: "XOF",
};

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <PaymentConfigurationPage />
    </QueryClientProvider>,
  );
}

describe("PaymentConfigurationPage", () => {
  beforeEach(() => fetchMock.mockReset());

  it("shows Stripe in test mode and names the key that is missing", async () => {
    fetchMock.mockResolvedValue(configured);
    renderPage();

    expect(await screen.findByText("Stripe")).toBeInTheDocument();
    expect(screen.getByText("Test mode: no real money moves")).toBeInTheDocument();
    expect(screen.getByText("Set STRIPE_WEBHOOK_SECRET in the backend environment.")).toBeInTheDocument();
    expect(screen.queryByText(/Set STRIPE_SECRET_KEY/)).not.toBeInTheDocument();
    expect(screen.getByText("/api/v1/payments/webhooks/stripe")).toBeInTheDocument();
  });

  it("warns when real money moves", async () => {
    fetchMock.mockResolvedValue({ ...configured, mode: "LIVE", webhookSecretConfigured: true });
    renderPage();

    expect(await screen.findByText("Live mode: real money moves")).toBeInTheDocument();
  });

  it("says when nothing is configured", async () => {
    fetchMock.mockResolvedValue({ ...configured, mode: "NOT_CONFIGURED", secretKeyConfigured: false, publishableKeyConfigured: false });
    renderPage();

    expect(await screen.findByText("Not configured")).toBeInTheDocument();
    expect(screen.getByText("Set STRIPE_SECRET_KEY in the backend environment.")).toBeInTheDocument();
  });
});
