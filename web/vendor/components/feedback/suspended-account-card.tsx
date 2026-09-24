"use client";

import { useState } from "react";
import Image from "next/image";
import { LifeBuoy, LogOut, TriangleAlert } from "lucide-react";
import { Button } from "@/components/ui/button";
import { LogoutDialog } from "@/components/layout/logout-dialog";

export function SuspendedAccountCard({ businessDisplayName }: { businessDisplayName: string }) {
  const [confirmOpen, setConfirmOpen] = useState(false);

  return (
    <div className="flex min-h-svh flex-col items-center justify-center gap-8 px-4 py-12">
      <Image src="/logo/icon.png" alt="Amansi" width={319} height={319} className="size-12 object-contain" />

      <div className="w-full max-w-md rounded-xl border bg-card p-8 text-center">
        <TriangleAlert className="mx-auto size-8 text-destructive" />
        <h1 className="mt-4 text-xl font-semibold tracking-tight">Account suspended</h1>
        <p className="mt-2 text-sm text-muted-foreground">
          {businessDisplayName} is currently suspended on Amansi. Contact support for details and next steps.
        </p>

        <div className="mt-6 flex flex-col gap-2 sm:flex-row sm:justify-center">
          <Button variant="outline" size="sm" asChild>
            <a href="mailto:support@amansi.com" className="gap-2">
              <LifeBuoy className="size-4" />
              Contact support
            </a>
          </Button>
          <Button variant="ghost" size="sm" className="gap-2" onClick={() => setConfirmOpen(true)}>
            <LogOut className="size-4" />
            Logout
          </Button>
        </div>
      </div>

      <LogoutDialog open={confirmOpen} onOpenChange={setConfirmOpen} />
    </div>
  );
}
