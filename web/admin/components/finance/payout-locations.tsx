import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { formatFranc, formatNumber } from "@/lib/analytics/format";
import type { LocationBalance } from "@/lib/analytics/location-balance";

export function PayoutLocations({ locations }: { locations: LocationBalance[] }) {
  return (
    <div className="overflow-hidden rounded-xl border bg-card">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>Location</TableHead>
            <TableHead className="text-right">Orders kept</TableHead>
            <TableHead className="text-right">Refunded</TableHead>
            <TableHead className="text-right">Awaiting payout</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {locations.map((location) => (
            <TableRow key={location.id}>
              <TableCell className="font-medium">{location.name}</TableCell>
              <TableCell className="text-right tabular-nums">{formatNumber(location.orders)}</TableCell>
              <TableCell className="text-right text-muted-foreground tabular-nums">{formatFranc(location.refundedFoodSales)}</TableCell>
              <TableCell className="text-right font-medium tabular-nums">{formatFranc(location.awaitingPayout)}</TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
  );
}
