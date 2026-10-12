"use client";

import { useState } from "react";
import Image from "next/image";
import Link from "next/link";
import { FilePenLine, LifeBuoy, LogOut, XCircle } from "lucide-react";
import { Button } from "@/components/ui/button";
import { DeleteAccountDialog } from "@/components/account/delete-account-dialog";
import { LogoutDialog } from "@/components/layout/logout-dialog";
import { RESUBMIT_PATH } from "@/lib/auth/constants";

export function RejectedApplicationCard({
  businessDisplayName,
  rejectionReason,
  canResubmit,
}: {
  businessDisplayName: string;
  rejectionReason: string | null;
  canResubmit: boolean;
}) {
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [deleteOpen, setDeleteOpen] = useState(false);

  return (
    <div className="flex min-h-svh flex-col items-center justify-center gap-8 px-4 py-12">
      <Image src="/logo/icon.png" alt="Naddina" width={319} height={319} className="size-12 object-contain" />

      <div className="w-full max-w-md rounded-xl border bg-card p-8 text-center">
        <XCircle className="mx-auto size-8 text-destructive" />
        <h1 className="mt-4 text-xl font-semibold tracking-tight">Application not approved</h1>
        <p className="mt-2 text-sm text-muted-foreground">
          The application for {businessDisplayName} was not approved.
        </p>
        {rejectionReason ? (
          <div className="mt-4 rounded-lg border border-destructive/40 bg-destructive/5 p-3 text-left text-sm">
            <p className="font-medium">Reason</p>
            <p className="mt-1 text-muted-foreground">{rejectionReason}</p>
          </div>
        ) : null}

        {canResubmit ? (
          <div className="mt-6">
            <Button className="w-full gap-2" asChild>
              <Link href={RESUBMIT_PATH}>
                <FilePenLine className="size-4" />
                Fix and resubmit
              </Link>
            </Button>
            <p className="mt-2 text-xs text-muted-foreground">
              Your account is kept. Update your details or documents and send them back for review.
            </p>
          </div>
        ) : (
          <p className="mt-4 text-sm text-muted-foreground">
            This decision is final and the application cannot be resubmitted. Contact support if you think this is a mistake.
          </p>
        )}

        <div className="mt-4 flex flex-col gap-2 sm:flex-row sm:justify-center">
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
