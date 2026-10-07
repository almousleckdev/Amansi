import type { PaymentConfiguration } from "./payment-configuration";
import type { PricingRules } from "./pricing-rules";

export function formatFcfa(amount: number): string {
  return `${amount.toLocaleString("fr-FR")} FCFA`.replace(/\s/g, " ");
}

export function formatPercent(basisPoints: number): string {
  const percent = basisPoints / 100;
  return `${Number.isInteger(percent) ? percent : percent.toFixed(2)} %`;
}

function km(meters: number): string {
  return `${meters / 1000} km`;
}

export type FeeBand = { range: string; fee: string };

export function deliveryFeeBands(rules: PricingRules): FeeBand[] {
  const bands: FeeBand[] = [];
  let from = 0;
  for (const tier of rules.tiers) {
    bands.push({ range: `${km(from)} to under ${km(tier.untilMetersExclusive)}`, fee: formatFcfa(tier.fee) });
    from = tier.untilMetersExclusive;
  }
  bands.push({
    range: `${km(rules.ramp.fromMeters)} to under ${km(rules.ramp.untilMetersExclusive)}`,
    fee: `${formatFcfa(rules.ramp.feeAtStart)} rising to ${formatFcfa(rules.ramp.feeAtEnd)}`,
  });
  bands.push({ range: `${km(rules.maxDeliveryMetersExclusive)} and further`, fee: "No delivery" });
  return bands;
}

export const PAYMENT_MODE_LABELS = {
  TEST: "Test mode: no real money moves",
  LIVE: "Live mode: real money moves",
  NOT_CONFIGURED: "Not configured",
} as const;

export function paymentChecks(configuration: PaymentConfiguration): { label: string; ok: boolean; help: string }[] {
  return [
    { label: "Secret key", ok: configuration.secretKeyConfigured, help: "Set STRIPE_SECRET_KEY in the backend environment." },
    { label: "Publishable key", ok: configuration.publishableKeyConfigured, help: "Set STRIPE_PUBLISHABLE_KEY in the backend environment." },
    { label: "Webhook signing secret", ok: configuration.webhookSecretConfigured, help: "Set STRIPE_WEBHOOK_SECRET in the backend environment." },
  ];
}
