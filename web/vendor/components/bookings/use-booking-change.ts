import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { BOOKINGS_KEY } from "@/lib/bookings/queries";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";
import { ApiError } from "@/types/api-error";

export function useBookingChange<T>(send: (input: T) => Promise<VendorBooking>, onChanged: (booking: VendorBooking) => void) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: send,
    onSuccess: onChanged,
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the booking."),
    onSettled: () => queryClient.invalidateQueries({ queryKey: BOOKINGS_KEY }),
  });
}
