import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { DeliveryStatusBadge } from "@/components/deliveries/delivery-status-badge";
import { formatDistance } from "@/lib/deliveries/format-distance";
import { formatMoment } from "@/lib/deliveries/format-moment";
import type { VendorDelivery } from "@/lib/deliveries/vendor-delivery";

function addressOf(delivery: VendorDelivery): string {
  return [delivery.dropoffLandmark, delivery.dropoffNeighborhood].filter(Boolean).join(", ");
}

export function DeliveryHistoryTable({ deliveries }: { deliveries: VendorDelivery[] }) {
  return (
    <div className="overflow-hidden rounded-xl border bg-card">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>Order</TableHead>
            <TableHead>Rider</TableHead>
            <TableHead>Delivered to</TableHead>
            <TableHead>Distance</TableHead>
            <TableHead>Picked up</TableHead>
            <TableHead>Delivered</TableHead>
            <TableHead>Status</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {deliveries.map((delivery) => (
            <TableRow key={delivery.deliveryId}>
              <TableCell>
                <span className="block font-medium">{delivery.orderReference}</span>
                <span className="block text-xs text-muted-foreground">{formatMoment(delivery.createdAt)}</span>
              </TableCell>
              <TableCell>{delivery.driverFirstName ?? "-"}</TableCell>
              <TableCell className="max-w-56 truncate">{addressOf(delivery)}</TableCell>
              <TableCell className="tabular-nums">{formatDistance(delivery.distanceMeters)}</TableCell>
              <TableCell className="tabular-nums">{formatMoment(delivery.pickedUpAt)}</TableCell>
              <TableCell className="tabular-nums">{formatMoment(delivery.deliveredAt)}</TableCell>
              <TableCell>
                <DeliveryStatusBadge status={delivery.status} />
              </TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
  );
}
