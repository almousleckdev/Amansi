"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import type { Feast } from "@/lib/promotions/feast";
import type { FeastForm } from "@/lib/promotions/feast-form";
import { feastBody, feastProblem } from "@/lib/promotions/form";
import { FEASTS_KEY, saveFeast } from "@/lib/promotions/queries";
import { ApiError } from "@/types/api-error";

export function FeastFormDialog({ feast, onClose }: { feast?: Feast; onClose: () => void }) {
  const queryClient = useQueryClient();
  const [form, setForm] = useState<FeastForm>({ name: feast?.name ?? "", startsOn: feast?.startsOn ?? "", endsOn: feast?.endsOn ?? "" });
  const problem = feastProblem(form);

  const mutation = useMutation({
    mutationFn: () => saveFeast(feastBody(form), feast?.id),
    onSuccess: async () => {
      toast.success("Calendar saved.");
      await queryClient.invalidateQueries({ queryKey: FEASTS_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save the event."),
  });

  function change(patch: Partial<FeastForm>) {
    setForm((current) => ({ ...current, ...patch }));
  }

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
            <DialogTitle>{feast ? `Edit ${feast.name}` : "New event"}</DialogTitle>
            <DialogDescription>Enter dates only once they are confirmed. Without them, restaurants see that the date is still to come.</DialogDescription>
          </DialogHeader>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="feast-name">Name</Label>
            <Input id="feast-name" maxLength={60} value={form.name} onChange={(event) => change({ name: event.target.value })} />
          </div>
          <div className="grid gap-4 sm:grid-cols-2">
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="feast-from">First day</Label>
              <Input id="feast-from" type="date" value={form.startsOn} onChange={(event) => change({ startsOn: event.target.value })} />
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="feast-until">Last day</Label>
              <Input id="feast-until" type="date" value={form.endsOn} onChange={(event) => change({ endsOn: event.target.value })} />
            </div>
          </div>
          {problem ? <p className="text-xs text-muted-foreground">{problem}</p> : null}
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending || problem !== null}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Save
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
