export type PricingRules = {
  currency: string;
  commissionBasisPoints: number;
  minimumOrder: number;
  driverFee: number;
  tiers: { untilMetersExclusive: number; fee: number }[];
  ramp: { fromMeters: number; untilMetersExclusive: number; feeAtStart: number; feeAtEnd: number };
  maxDeliveryMetersExclusive: number;
};
