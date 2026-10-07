export type PaymentConfiguration = {
  provider: string;
  mode: "TEST" | "LIVE" | "NOT_CONFIGURED";
  secretKeyConfigured: boolean;
  publishableKeyConfigured: boolean;
  webhookSecretConfigured: boolean;
  webhookPath: string;
  currency: string;
};
