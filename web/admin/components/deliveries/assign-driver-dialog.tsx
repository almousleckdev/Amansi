"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { useDrivers } from "@/components/deliveries/use-driver-names";
import { DELIVERIES_KEY, assignDelivery } from "@/lib/deliveries/queries";
import type { AdminDelivery } from "@/lib/deliveries/admin-delivery";
import { ApiError } from "@/types/api-error";

type AssignDriverDialogProps = {
  delivery: AdminDelivery;
  onClose: () => void;
};

export function AssignDriverDialog({ delivery, onClose }: AssignDriverDialogProps) {
  const queryClient = useQueryClient();
  const { drivers } = useDrivers();
  const [driverId, setDriverId] = useState("");
  const approved = drivers.filter((driver) => driver.status === "APPROVED");

  const mutation = useMutation({
    mutationFn: () => assignDelivery(delivery.id, driverId),
    onSuccess: async () => {
      toast.success("Rider assigned.");
      await queryClient.invalidateQueries({ queryKey: DELIVERIES_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not assign the rider."),
  });

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form
          onSubmit={(event) => {
            event.preventDefault();
            mutation.mutate();
          }}
          className="flex flex-col gap-4"
        >
          <DialogHeader>
            <DialogTitle>Assign a rider</DialogTitle>
            <DialogDescription>
              Order {delivery.orderReference} goes straight to the rider you choose, without waiting for offers.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="assign-rider">Rider</Label>
            <Select value={driverId} onValueChange={setDriverId}>
              <SelectTrigger id="assign-rider" className="w-full">
                <SelectValue placeholder="Choose an approved rider" />
              </SelectTrigger>
              <SelectContent>
                {approved.map((driver) => (
                  <SelectItem key={driver.id} value={driver.id}>
                    {driver.fullName ?? driver.phoneNumber}
                    {driver.fullName ? ` · ${driver.phoneNumber}` : ""}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending || driverId === ""}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Assign rider
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
