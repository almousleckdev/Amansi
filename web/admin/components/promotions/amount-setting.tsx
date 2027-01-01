"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { optionalNumber } from "@/lib/promotions/form";
import { ApiError } from "@/types/api-error";

type AmountSettingProps = {
  id: string;
  title: string;
  description: string;
  label: string;
  saved: number | null;
  refused: (amount: number | null) => boolean;
  save: (amount: number | null) => Promise<unknown>;
  queryKey: readonly string[];
  canManage: boolean;
};

export function AmountSetting({ id, title, description, label, saved, refused, save, queryKey, canManage }: AmountSettingProps) {
  const queryClient = useQueryClient();
  const [typed, setTyped] = useState<string | null>(null);
  const current = saved === null ? "" : String(saved);
  const value = typed ?? current;

  const mutation = useMutation({
    mutationFn: () => save(optionalNumber(value)),
    onSuccess: async () => {
      await queryClient.invalidateQueries({ queryKey });
      setTyped(null);
      toast.success(`${title}: saved.`);
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save the amount."),
  });

  return (
    <form
      className="flex flex-col gap-3 rounded-2xl border bg-card p-4"
      onSubmit={(event) => {
        event.preventDefault();
        mutation.mutate();
      }}
    >
      <div>
        <h2 className="text-sm font-semibold">{title}</h2>
        <p className="text-xs text-muted-foreground">{description}</p>
      </div>
      <div className="flex items-end gap-2">
        <div className="flex flex-1 flex-col gap-1.5">
          <Label htmlFor={id}>{label}</Label>
          <Input id={id} inputMode="numeric" disabled={!canManage} value={value} onChange={(event) => setTyped(event.target.value.replace(/\D/g, ""))} />
        </div>
        {canManage ? (
          <Button type="submit" variant="outline" disabled={value === current || refused(optionalNumber(value)) || mutation.isPending}>
            Save
          </Button>
        ) : null}
      </div>
    </form>
  );
}
