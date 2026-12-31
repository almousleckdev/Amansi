"use client";

import { Button } from "@/components/ui/button";
import { AttendanceBadge } from "@/components/bookings/attendance-badge";
import { useBookingChange } from "@/components/bookings/use-booking-change";
import { useAuth } from "@/components/providers/auth-provider";
import { recordAttendance } from "@/lib/bookings/actions";
import { ATTENDANCE_ACTION_LABELS } from "@/lib/bookings/attendance-labels";
import type { AttendanceAction } from "@/lib/bookings/attendance-action";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";

type BookingAttendanceProps = { booking: VendorBooking; onChanged: (booking: VendorBooking) => void };

export function BookingAttendance({ booking, onChanged }: BookingAttendanceProps) {
  const canUpdate = useAuth().can("BOOKING_UPDATE");
  const record = useBookingChange((action: AttendanceAction) => recordAttendance(booking.id, action), onChanged);

  if (booking.status !== "ACCEPTED") {
    return null;
  }

  const actions = canUpdate ? booking.attendanceActions : [];

  return (
    <section aria-label="Attendance" className="flex flex-col gap-3 rounded-lg border p-3 text-sm">
      <div className="flex items-center justify-between gap-3">
        <p className="text-xs font-medium text-muted-foreground">Attendance</p>
        <AttendanceBadge booking={booking} />
      </div>
      {actions.length > 0 ? (
        <div className="flex flex-wrap gap-2">
          {actions.map((action, index) => (
            <Button
              key={action}
              type="button"
              size="sm"
              variant={index === 0 && action !== "CLEAR" ? "default" : "outline"}
              disabled={record.isPending}
              onClick={() => record.mutate(action)}
            >
              {ATTENDANCE_ACTION_LABELS[action]}
            </Button>
          ))}
        </div>
      ) : booking.attendance === null ? (
        <p className="text-muted-foreground">You can record the arrival from one hour before.</p>
      ) : null}
    </section>
  );
}
