"use client";

import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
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
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import { Textarea } from "@/components/ui/textarea";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { VendorDocument } from "@/components/vendors/vendor-documents";
import { clientFetch } from "@/lib/api/client";
import {
  DRIVER_ACTIONS_BY_STATUS,
  DRIVER_ACTION_PERMISSIONS,
  DRIVER_STATUS_LABELS,
  VEHICLE_LABELS,
  actionCopy,
} from "@/lib/drivers/presentation";
import type { DriverAction, DriverApplicationDetail } from "@/lib/drivers/types";
import { ApiError } from "@/types/api";

function Field({ label, value }: { label: string; value: string | null | undefined }) {
  return (
    <div className="flex items-start justify-between gap-4 border-b py-2 text-sm last:border-b-0">
      <span className="text-muted-foreground">{label}</span>
      <span className="text-right font-medium">{value || "—"}</span>
    </div>
  );
}

function Section({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <section className="rounded-lg border p-4">
      <h3 className="mb-2 text-xs font-semibold tracking-wide text-muted-foreground uppercase">{title}</h3>
      {children}
    </section>
  );
}

function formatDate(value: string | null | undefined): string {
  return value ? new Date(value).toLocaleString() : "Not accepted";
}

export function DriverDetailSheet({ driverId, onClose }: { driverId: string | null; onClose: () => void }) {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const [pendingAction, setPendingAction] = useState<DriverAction | null>(null);
  const [rejectionReason, setRejectionReason] = useState("");

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["driver-application", driverId],
    queryFn: () => clientFetch<DriverApplicationDetail>(`/api/drivers/${driverId}`),
    enabled: driverId !== null,
  });

  function closeConfirmation() {
    setPendingAction(null);
    setRejectionReason("");
  }

  const mutation = useMutation({
    mutationFn: (action: DriverAction) =>
      clientFetch(
        `/api/drivers/${driverId}/${action}`,
        action === "reject"
          ? { method: "POST", body: { reason: rejectionReason.trim() } }
          : { method: "POST" },
      ),
    onSuccess: async () => {
      toast.success("Status updated.");
      closeConfirmation();
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: ["driver-applications"] }),
        queryClient.invalidateQueries({ queryKey: ["driver-application", driverId] }),
      ]);
    },
    onError: (mutationError) => {
      toast.error(mutationError instanceof ApiError ? mutationError.message : "Could not update the status.");
      closeConfirmation();
    },
  });

  const status = data?.summary.status;
  const availableActions =
    data && status
      ? DRIVER_ACTIONS_BY_STATUS[status].filter((action) => {
          if (action === "approve" && status === "PENDING_APPROVAL" && !data.summary.submitted) return false;
          return can(DRIVER_ACTION_PERMISSIONS[action]);
        })
      : [];

  return (
    <>
      <Sheet open={driverId !== null} onOpenChange={(open) => !open && onClose()}>
        <SheetContent className="w-full overflow-y-auto sm:max-w-2xl">
          <SheetHeader>
            <SheetTitle>{data?.summary.fullName ?? data?.summary.phoneNumber ?? "Driver application"}</SheetTitle>
            <SheetDescription>{data ? data.summary.phoneNumber : "Loading application details…"}</SheetDescription>
          </SheetHeader>

          <div className="flex flex-col gap-4 px-4 pb-6">
            {isLoading ? (
              <>
                <Skeleton className="h-32 w-full" />
                <Skeleton className="h-32 w-full" />
                <Skeleton className="h-56 w-full" />
              </>
            ) : null}

            {isError ? (
              <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
            ) : null}

            {data && status ? (
              <>
                <div className="flex items-center justify-between gap-3">
                  <Badge variant={status === "APPROVED" ? "default" : "secondary"}>{DRIVER_STATUS_LABELS[status]}</Badge>
                  <div className="flex flex-wrap justify-end gap-2">
                    {availableActions.map((action) => {
                      const copy = actionCopy(action, status);
                      return (
                        <Button
                          key={action}
                          size="sm"
                          variant={copy.destructive ? "outline" : "default"}
                          onClick={() => setPendingAction(action)}
                        >
                          {copy.label}
                        </Button>
                      );
                    })}
                  </div>
                </div>

                {status === "REJECTED" && data.summary.rejectionReason ? (
                  <div className="rounded-lg border border-destructive/40 bg-destructive/5 p-3 text-sm">
                    <p className="font-medium">Rejection reason</p>
                    <p className="mt-1 text-muted-foreground">{data.summary.rejectionReason}</p>
                  </div>
                ) : null}

                {!data.summary.submitted ? (
                  <p className="rounded-lg border border-dashed p-3 text-sm text-muted-foreground">
                    This driver has not submitted their application yet, so it cannot be approved.
                  </p>
                ) : null}

                <Section title="Applicant">
                  <Field label="Full name" value={data.summary.fullName} />
                  <Field label="Phone" value={data.summary.phoneNumber} />
                  <Field label="City" value={data.summary.city} />
                  <Field label="Province" value={data.summary.province} />
                  <Field label="National ID number" value={data.documents?.nationalIdNumber} />
                  <Field label="Submitted" value={data.summary.submittedAt ? new Date(data.summary.submittedAt).toLocaleString() : null} />
                </Section>

                <Section title="Vehicle">
                  <Field label="Type" value={data.vehicle ? (VEHICLE_LABELS[data.vehicle.vehicleType] ?? data.vehicle.vehicleType) : null} />
                  <Field label="Plate number" value={data.vehicle?.plateNumber} />
                  <Field label="Colour" value={data.vehicle?.color} />
                </Section>

                <Section title="Emergency contact">
                  <Field label="Name" value={data.emergencyContact?.name} />
                  <Field label="Relationship" value={data.emergencyContact?.relationship} />
                  <Field label="Phone" value={data.emergencyContact?.phone} />
                  <Field label="Address" value={data.emergencyContact?.address} />
                </Section>

                <Section title="Consents">
                  <Field label="Terms of Service" value={formatDate(data.consents?.acceptedTermsAt)} />
                  <Field label="Privacy Policy" value={formatDate(data.consents?.acceptedPrivacyAt)} />
                  <Field label="Code of Conduct" value={formatDate(data.consents?.acceptedCodeOfConductAt)} />
                  <Field label="Good-standing declaration" value={data.consents?.declaredGoodStanding ? "Declared" : "Not declared"} />
                </Section>

                <Section title="Documents">
                  <div className="flex flex-col gap-4">
                    <div className="grid gap-4 sm:grid-cols-2">
                      <VendorDocument label="Profile photo" url={data.documents?.profilePhotoUrl ?? null} />
                      <VendorDocument label="Vehicle registration" url={data.documents?.vehicleRegistrationUrl ?? null} />
                      <VendorDocument label="National ID (front)" url={data.documents?.nationalIdFrontUrl ?? null} />
                      <VendorDocument label="National ID (back)" url={data.documents?.nationalIdBackUrl ?? null} />
                      <VendorDocument label="Driving licence (front)" url={data.documents?.drivingLicenseFrontUrl ?? null} />
                      <VendorDocument label="Driving licence (back)" url={data.documents?.drivingLicenseBackUrl ?? null} />
                      {data.documents?.commercialPermitUrl ? (
                        <VendorDocument label="Commercial permit" url={data.documents.commercialPermitUrl} />
                      ) : null}
                      {data.documents?.insuranceUrl ? (
                        <VendorDocument label="Insurance" url={data.documents.insuranceUrl} />
                      ) : null}
                    </div>
                  </div>
                </Section>
              </>
            ) : null}
          </div>
        </SheetContent>
      </Sheet>

      <AlertDialog open={pendingAction !== null} onOpenChange={(open) => !open && closeConfirmation()}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>{pendingAction && status ? actionCopy(pendingAction, status).title : ""}</AlertDialogTitle>
            <AlertDialogDescription>
              {pendingAction && status ? actionCopy(pendingAction, status).description : ""}
            </AlertDialogDescription>
          </AlertDialogHeader>
          {pendingAction === "reject" ? (
            <div className="flex flex-col gap-2">
              <Label htmlFor="driver-rejection-reason">Reason shown to the driver</Label>
              <Textarea
                id="driver-rejection-reason"
                value={rejectionReason}
                onChange={(event) => setRejectionReason(event.target.value)}
                maxLength={1000}
                rows={4}
                placeholder="e.g. Your driving licence photo is unreadable. Please upload a clearer photo."
              />
            </div>
          ) : null}
          <AlertDialogFooter>
            <AlertDialogCancel disabled={mutation.isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={mutation.isPending || (pendingAction === "reject" && rejectionReason.trim().length === 0)}
              onClick={(event) => {
                event.preventDefault();
                if (pendingAction) mutation.mutate(pendingAction);
              }}
            >
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Confirm
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  );
}
