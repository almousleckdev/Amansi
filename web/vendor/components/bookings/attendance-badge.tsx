import { Badge } from "@/components/ui/badge";
import { attendanceLabel } from "@/lib/bookings/attendance-labels";
import type { AttendanceFacts } from "@/lib/bookings/attendance-facts";

export function AttendanceBadge({ booking }: { booking: AttendanceFacts }) {
  const here = booking.attendance === "ARRIVED" && booking.leftAt === null;
  const absent = booking.attendance === "NO_SHOW";
  return <Badge variant={here ? "default" : absent ? "destructive" : "secondary"}>{attendanceLabel(booking)}</Badge>;
}
