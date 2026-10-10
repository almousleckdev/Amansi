"use client";

import { useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { Loader2 } from "lucide-react";
import { toast } from "sonner";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { PASSWORD_CONFIRMATION_FAILED, deleteAccountErrorMessage } from "@/lib/account/delete-account-error-message";
import { LOGIN_PATH } from "@/lib/auth/constants";
import { ApiError } from "@/types/api-error";

type DeleteAccountDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
};

const OWNER_DESCRIPTION =
  "You are the owner, so this closes your business. Enter your password to confirm. The business is delisted, every staff account is removed, and your name, phone number, identity documents, business contact details, logo and messages are permanently erased. Past orders stay in anonymous form for accounting. This cannot be undone.";

const STAFF_DESCRIPTION =
  "Enter your password to confirm. Your name, phone number and sign-in are permanently erased and you are signed out. Your business and the rest of its team are not affected. This cannot be undone.";

export function DeleteAccountDialog({ open, onOpenChange }: DeleteAccountDialogProps) {
  const { profile } = useAuth();
  const router = useRouter();
  const [password, setPassword] = useState("");

  const mutation = useMutation({
    mutationFn: () => clientFetch("/api/account/delete", { method: "POST", body: { password } }),
    onSuccess: async () => {
      await import("@/lib/push/web-push").then(({ disablePush }) => disablePush()).catch(() => undefined);
      router.push(LOGIN_PATH);
      router.refresh();
    },
    onError: (error) => {
      toast.error(deleteAccountErrorMessage(error));
      if (error instanceof ApiError && error.code === PASSWORD_CONFIRMATION_FAILED) {
        setPassword("");
        return;
      }
      closeDialog(false);
    },
  });

  const closeDialog = (next: boolean) => {
    if (!next) setPassword("");
    onOpenChange(next);
  };

  return (
    <AlertDialog open={open} onOpenChange={closeDialog}>
      <AlertDialogContent>
        <AlertDialogHeader>
          <AlertDialogTitle>{profile.role === "OWNER" ? "Close your business and delete your account?" : "Delete your account?"}</AlertDialogTitle>
          <AlertDialogDescription>{profile.role === "OWNER" ? OWNER_DESCRIPTION : STAFF_DESCRIPTION}</AlertDialogDescription>
        </AlertDialogHeader>
        <div className="space-y-2">
          <Label htmlFor="delete-account-password">Password</Label>
          <Input
            id="delete-account-password"
            type="password"
            autoComplete="current-password"
            className="h-11"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
            disabled={mutation.isPending}
          />
        </div>
        <AlertDialogFooter>
          <AlertDialogCancel disabled={mutation.isPending}>Cancel</AlertDialogCancel>
          <AlertDialogAction
            variant="destructive"
            disabled={mutation.isPending || password.length === 0}
            onClick={(event) => {
              event.preventDefault();
              mutation.mutate();
            }}
          >
            {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
            Delete account
          </AlertDialogAction>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  );
}
