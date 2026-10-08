"use client";

import { useState } from "react";
import { BellRing } from "lucide-react";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { enablePush } from "@/lib/push/web-push";
import type { PushPermissionState } from "@/lib/push/push-permission-state";

type PushPromptProps = {
  onResolved: (state: PushPermissionState) => void;
  onDismiss: () => void;
};

export function PushPrompt({ onResolved, onDismiss }: PushPromptProps) {
  const [busy, setBusy] = useState(false);

  async function turnOn() {
    setBusy(true);
    try {
      onResolved(await enablePush());
    } catch {
      toast.error("Could not turn on alerts. Please try again.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <section
      aria-label="Delivery alerts"
      className="mx-4 mt-4 flex flex-col gap-3 rounded-xl border bg-card p-3 sm:flex-row sm:items-center sm:justify-between md:mx-6"
    >
      <div className="flex items-start gap-3">
        <BellRing className="mt-0.5 size-4 shrink-0 text-muted-foreground" />
        <p className="text-sm text-muted-foreground">
          Get an alert when a delivery needs your attention, even when this tab is in the background.
        </p>
      </div>
      <div className="flex shrink-0 gap-2">
        <Button size="sm" variant="ghost" onClick={onDismiss} disabled={busy}>
          Not now
        </Button>
        <Button size="sm" onClick={() => void turnOn()} disabled={busy}>
          Turn on alerts
        </Button>
      </div>
    </section>
  );
}
