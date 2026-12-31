"use client";

import { useState } from "react";
import { useMutation, useQueryClient, type QueryKey } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { PreparationTimeDialog } from "@/components/orders/preparation-time-dialog";
import { ReasonDialog } from "@/components/orders/reason-dialog";
import { ApiError } from "@/types/api-error";

export type ActionSpec<A extends string> = {
  action: A;
  label: string;
  destructive?: boolean;
  reasonDialog?: { title: string; confirmLabel: string; description?: string };
  preparationDialog?: { title: string; confirmLabel: string };
};

type RespondActionsProps<A extends string> = {
  specs: ActionSpec<A>[];
  run: (action: A, reason?: string, preparationMinutes?: number) => Promise<unknown>;
  successMessages: Record<A, string>;
  queryKey: QueryKey;
  canUpdate: boolean;
  readOnlyMessage: string;
  changedMessage: string;
  failureMessage: string;
  onDone: () => void;
};

export function RespondActions<A extends string>({
  specs,
  run,
  successMessages,
  queryKey,
  canUpdate,
  readOnlyMessage,
  changedMessage,
  failureMessage,
  onDone,
}: RespondActionsProps<A>) {
  const queryClient = useQueryClient();
  const [reasonSpec, setReasonSpec] = useState<ActionSpec<A> | null>(null);
  const [preparationSpec, setPreparationSpec] = useState<ActionSpec<A> | null>(null);

  const mutation = useMutation({
    mutationFn: ({ action, reason, preparationMinutes }: { action: A; reason?: string; preparationMinutes?: number }) =>
      run(action, reason, preparationMinutes),
    onSuccess: async (_, variables) => {
      toast.success(successMessages[variables.action]);
      await queryClient.invalidateQueries({ queryKey });
      setReasonSpec(null);
      setPreparationSpec(null);
      onDone();
    },
    onError: async (error) => {
      if (error instanceof ApiError && error.status === 409) {
        toast.error(changedMessage);
        setReasonSpec(null);
        setPreparationSpec(null);
        await queryClient.invalidateQueries({ queryKey });
        return;
      }
      toast.error(error instanceof ApiError ? error.message : failureMessage);
    },
  });

  if (!canUpdate) {
    return <p className="text-sm text-muted-foreground">{readOnlyMessage}</p>;
  }

  if (specs.length === 0) {
    return null;
  }

  const activeAction = mutation.isPending ? mutation.variables?.action : undefined;

  function handleClick(spec: ActionSpec<A>) {
    if (spec.reasonDialog) {
      setReasonSpec(spec);
      return;
    }
    if (spec.preparationDialog) {
      setPreparationSpec(spec);
      return;
    }
    mutation.mutate({ action: spec.action });
  }

  async function handleReasonConfirm(reason: string) {
    if (!reasonSpec) return;
    try {
      await mutation.mutateAsync({ action: reasonSpec.action, reason });
    } catch {
      return;
    }
  }

  async function handlePreparationConfirm(preparationMinutes: number) {
    if (!preparationSpec) return;
    try {
      await mutation.mutateAsync({ action: preparationSpec.action, preparationMinutes });
    } catch {
      return;
    }
  }

  return (
    <>
      <div className="flex flex-wrap gap-2">
        {specs.map((spec) => (
          <Button
            key={spec.action}
            type="button"
            variant={spec.destructive ? "destructive" : "default"}
            disabled={mutation.isPending}
            onClick={() => handleClick(spec)}
          >
            {activeAction === spec.action ? <Loader2 className="animate-spin" /> : null}
            {spec.label}
          </Button>
        ))}
      </div>

      {reasonSpec?.reasonDialog ? (
        <ReasonDialog
          open
          title={reasonSpec.reasonDialog.title}
          confirmLabel={reasonSpec.reasonDialog.confirmLabel}
          description={reasonSpec.reasonDialog.description}
          pending={mutation.isPending}
          onConfirm={handleReasonConfirm}
          onCancel={() => setReasonSpec(null)}
        />
      ) : null}

      {preparationSpec?.preparationDialog ? (
        <PreparationTimeDialog
          open
          title={preparationSpec.preparationDialog.title}
          confirmLabel={preparationSpec.preparationDialog.confirmLabel}
          pending={mutation.isPending}
          onConfirm={handlePreparationConfirm}
          onCancel={() => setPreparationSpec(null)}
        />
      ) : null}
    </>
  );
}
