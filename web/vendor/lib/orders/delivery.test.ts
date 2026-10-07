import { describe, expect, it } from "vitest";
import { deliveryAddressLine, deliveryMapUrl, nameInitial } from "@/lib/orders/delivery";
import type { OrderDelivery } from "@/lib/orders/order-delivery";

const delivery: OrderDelivery = {
  label: "Home",
  recipientName: "Awa Traore",
  recipientPhone: "+22370000000",
  landmark: "blue gate near Total",
  street: "Rue 1",
  neighborhood: null,
  city: "Bamako",
  buildingDetails: null,
  note: null,
};

describe("delivery helpers", () => {
  it("joins only the address parts that were given", () => {
    expect(deliveryAddressLine(delivery)).toBe("Rue 1, Bamako, blue gate near Total");
  });

  it("links to the address on the map without ever using the customer's GPS pin", () => {
    expect(deliveryMapUrl(delivery)).toBe(
      "https://www.google.com/maps/search/?api=1&query=Rue%201%2C%20Bamako%2C%20blue%20gate%20near%20Total",
    );
  });

  it("takes the first letter of a name and falls back when there is none", () => {
    expect(nameInitial("  awa")).toBe("A");
    expect(nameInitial(null)).toBe("?");
  });
});
