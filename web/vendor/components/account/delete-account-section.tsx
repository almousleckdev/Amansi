"use client";

import { useState } from "react";
import { Button } from "@/components/ui/button";
import { DeleteAccountDialog } from "@/components/account/delete-account-dialog";

export function DeleteAccountSection() {
  const [open, setOpen] = useState(false);

  return (
    <section className="rounded-lg border border-destructive/30 p-4">
      <h2 className="mb-2 text-xs font-semibold tracking-wide text-destructive uppercase">Delete account</h2>
      <p className="mb-4 text-sm text-muted-foreground">
        Permanently erase your personal data and close your access. Orders and payments already made stay in anonymous
        form for accounting.
      </p>
      <Button variant="destructive" className="h-10" onClick={() => setOpen(true)}>
        Delete account
      </Button>
      <DeleteAccountDialog open={open} onOpenChange={setOpen} />
    </section>
  );
}
