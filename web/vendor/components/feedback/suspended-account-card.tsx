"use client";

import { useState } from "react";
import Image from "next/image";
import { LifeBuoy, LogOut, TriangleAlert } from "lucide-react";
import { Button } from "@/components/ui/button";
import { SubscriptionNotice } from "@/components/subscription/subscription-notice";
import { DeleteAccountDialog } from "@/components/account/delete-account-dialog";
import { LogoutDialog } from "@/components/layout/logout-dialog";
import type { BusinessStatus } from "@/lib/auth/business-status";

type RestrictedStatus = Extract<BusinessStatus, "SUSPENDED" | "DEACTIVATED" | "DELETED">;

const COPY: Record<RestrictedStatus, { title: string; message: (name: string) => string; showsReason: boolean }> = {
  SUSPENDED: {
    title: "Account suspended",
    message: (name) => `${name} is currently suspended on Naddina. Contact support for details and next steps.`,
    showsReason: true,
  },
  DEACTIVATED: {
    title: "Account deactivated",
    message: (name) => `${name} has been deactivated and can no longer operate on Naddina.`,
    showsReason: true,
  },
  DELETED: {
    title: "Business removed",
    message: (name) => `${name} has been removed from Naddina. Contact support if you think this is a mistake.`,
    showsReason: false,
  },
};

export function SuspendedAccountCard({
  businessDisplayName,
  status,
  reason,
}: {
  businessDisplayName: string;
  status: BusinessStatus;
  reason: string | null;
}) {
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [deleteOpen, setDeleteOpen] = useState(false);
  const copy = COPY[status as RestrictedStatus] ?? COPY.SUSPENDED;

  return (
    <div className="flex min-h-svh flex-col items-center justify-center gap-8 px-4 py-12">
      <Image src="/logo/icon.png" alt="Naddina" width={319} height={319} className="size-12 object-contain" />

      <div className="w-full max-w-md rounded-xl border bg-card p-8 text-center">
        <TriangleAlert className="mx-auto size-8 text-destructive" />
        <h1 className="mt-4 text-xl font-semibold tracking-tight">{copy.title}</h1>
        <p className="mt-2 text-sm text-muted-foreground">{copy.message(businessDisplayName)}</p>
        {copy.showsReason && reason ? (
          <div className="mt-4 rounded-lg border border-destructive/40 bg-destructive/5 p-3 text-left text-sm">
            <p className="font-medium">Reason</p>
            <p className="mt-1 text-muted-foreground">{reason}</p>
          </div>
        ) : null}

        <SubscriptionNotice className="mt-4 text-left" />

        <div className="mt-6 flex flex-col gap-2 sm:flex-row sm:justify-center">
          <Button variant="outline" size="sm" asChild>
            <a href="mailto:support@naddinaexpress.com" className="gap-2">
              <LifeBuoy className="size-4" />
              Contact support
            </a>
          </Button>
          <Button variant="ghost" size="sm" className="gap-2" onClick={() => setConfirmOpen(true)}>
            <LogOut className="size-4" />
            Logout
          </Button>
          <Button variant="ghost" size="sm" className="text-destructive" onClick={() => setDeleteOpen(true)}>
            Delete account
          </Button>
        </div>
      </div>

      <LogoutDialog open={confirmOpen} onOpenChange={setConfirmOpen} />
      <DeleteAccountDialog open={deleteOpen} onOpenChange={setDeleteOpen} />
    </div>
  );
}
