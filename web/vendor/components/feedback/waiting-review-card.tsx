"use client";

import { useState } from "react";
import Image from "next/image";
import { Clock, LifeBuoy, LogOut } from "lucide-react";
import { Button } from "@/components/ui/button";
import { DeleteAccountDialog } from "@/components/account/delete-account-dialog";
import { LogoutDialog } from "@/components/layout/logout-dialog";

export function WaitingReviewCard({ businessDisplayName }: { businessDisplayName: string }) {
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [deleteOpen, setDeleteOpen] = useState(false);

  return (
    <div className="flex min-h-svh flex-col items-center justify-center gap-8 px-4 py-12">
      <Image src="/logo/icon.png" alt="Naddina" width={319} height={319} className="size-12 object-contain" />

      <div className="w-full max-w-md rounded-xl border bg-card p-8 text-center">
        <Clock className="mx-auto size-8 text-muted-foreground" />
        <h1 className="mt-4 text-xl font-semibold tracking-tight">Your application is under review</h1>
        <p className="mt-2 text-sm text-muted-foreground">
          Our team is reviewing {businessDisplayName}&apos;s business information and documents. You will be
          notified as soon as a decision has been made.
        </p>

        <dl className="mt-6 space-y-2 rounded-lg border bg-muted/30 p-4 text-left text-sm">
          <div className="flex items-center justify-between">
            <dt className="text-muted-foreground">Status</dt>
            <dd className="font-medium">Pending review</dd>
          </div>
        </dl>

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
