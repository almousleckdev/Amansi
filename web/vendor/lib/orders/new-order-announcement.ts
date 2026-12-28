import type { VendorOrder } from "./vendor-order";

const STARTS_WITH_A_VOWEL = /^[aeiouàâäéèêëîïôöùûü]/i;

export function newOrderAnnouncement(order: Pick<VendorOrder, "customer">): string {
  const name = order.customer?.name?.trim();
  if (!name) return "Vous avez une nouvelle commande.";
  return `Vous avez une nouvelle commande ${STARTS_WITH_A_VOWEL.test(name) ? "d’" : "de "}${name}.`;
}
