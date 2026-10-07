import type { OrderDelivery } from "@/lib/orders/order-delivery";

export function deliveryAddressLine(delivery: OrderDelivery): string {
  return [delivery.street, delivery.neighborhood, delivery.city, delivery.buildingDetails, delivery.landmark]
    .filter((part): part is string => Boolean(part))
    .join(", ");
}

export function deliveryMapUrl(delivery: OrderDelivery): string {
  return `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(deliveryAddressLine(delivery))}`;
}

export function nameInitial(name: string | null): string {
  const trimmed = name?.trim();
  return trimmed ? trimmed.charAt(0).toUpperCase() : "?";
}
