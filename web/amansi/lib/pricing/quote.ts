import { PRICING } from "@/lib/config/pricing";
import type { PriceQuote } from "./price-quote";

export function quoteOrder(foodTotal: number, distanceKm: number): PriceQuote {
  const rawDelivery = PRICING.deliveryBase + PRICING.deliveryPerKm * distanceKm;
  const deliveryFee = Math.min(PRICING.deliveryCap, Math.round(rawDelivery));
  const serviceFee = PRICING.serviceFee;
  return {
    foodTotal,
    deliveryFee,
    serviceFee,
    total: foodTotal + deliveryFee + serviceFee,
  };
}
