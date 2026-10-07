import { MapPin, Phone } from "lucide-react";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { deliveryAddressLine, deliveryMapUrl, nameInitial } from "@/lib/orders/delivery";
import type { VendorOrder } from "@/lib/orders/vendor-order";

type OrderCustomerCardProps = {
  order: VendorOrder;
};

export function OrderCustomerCard({ order }: OrderCustomerCardProps) {
  const { customer, delivery } = order;
  const displayName = customer?.name ?? delivery.recipientName ?? "Customer";
  const receiver = delivery.recipientName && delivery.recipientName !== displayName ? delivery.recipientName : null;

  return (
    <section className="rounded-xl border p-4">
      <div className="flex items-center gap-3">
        <Avatar size="lg" className="size-12">
          {customer?.avatarUrl ? <AvatarImage src={customer.avatarUrl} alt={`${displayName} profile photo`} /> : null}
          <AvatarFallback>{nameInitial(displayName)}</AvatarFallback>
        </Avatar>
        <div className="min-w-0">
          <p className="truncate font-medium">{displayName}</p>
          {receiver ? <p className="truncate text-xs text-muted-foreground">Receiver: {receiver}</p> : null}
          {delivery.label ? <p className="truncate text-xs text-muted-foreground">{delivery.label}</p> : null}
        </div>
      </div>

      <dl className="mt-4 flex flex-col gap-3 text-sm">
        {delivery.recipientPhone ? (
          <div className="flex items-start gap-2">
            <Phone className="mt-0.5 size-4 shrink-0 text-muted-foreground" aria-hidden />
            <dt className="sr-only">Phone</dt>
            <dd>
              <a href={`tel:${delivery.recipientPhone}`} className="font-medium hover:underline">
                {delivery.recipientPhone}
              </a>
            </dd>
          </div>
        ) : null}
        <div className="flex items-start gap-2">
          <MapPin className="mt-0.5 size-4 shrink-0 text-muted-foreground" aria-hidden />
          <dt className="sr-only">Delivery address</dt>
          <dd className="flex flex-col gap-1">
            <span>{deliveryAddressLine(delivery)}</span>
            <a
              href={deliveryMapUrl(delivery)}
              target="_blank"
              rel="noopener noreferrer"
              className="text-xs font-medium text-primary hover:underline"
            >
              Open in Google Maps
            </a>
          </dd>
        </div>
      </dl>
    </section>
  );
}
