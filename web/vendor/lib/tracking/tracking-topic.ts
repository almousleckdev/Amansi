export function trackingTopic(deliveryId: string): string {
  return `/topic/tracking.delivery.${deliveryId}`;
}
