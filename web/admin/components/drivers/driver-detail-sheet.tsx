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
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import { DetailField, DetailSection, RejectionReasonField, RejectionReasonNotice } from "@/components/detail/detail-parts";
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
                  <RejectionReasonNotice reason={data.summary.rejectionReason} />
                ) : null}

                {!data.summary.submitted ? (
                  <p className="rounded-lg border border-dashed p-3 text-sm text-muted-foreground">
                    This driver has not submitted their application yet, so it cannot be approved.
                  </p>
                ) : null}

                <DetailSection title="Applicant">
                  <DetailField label="Full name" value={data.summary.fullName} />
                  <DetailField label="Phone" value={data.summary.phoneNumber} />
                  <DetailField label="City" value={data.summary.city} />
                  <DetailField label="Province" value={data.summary.province} />
                  <DetailField label="National ID number" value={data.documents?.nationalIdNumber} />
                  <DetailField label="Submitted" value={data.summary.submittedAt ? new Date(data.summary.submittedAt).toLocaleString() : null} />
                </DetailSection>

                <DetailSection title="Vehicle">
                  <DetailField label="Type" value={data.vehicle ? (VEHICLE_LABELS[data.vehicle.vehicleType] ?? data.vehicle.vehicleType) : null} />
                  <DetailField label="Plate number" value={data.vehicle?.plateNumber} />
                  <DetailField label="Colour" value={data.vehicle?.color} />
                </DetailSection>

                <DetailSection title="Emergency contact">
                  <DetailField label="Name" value={data.emergencyContact?.name} />
                  <DetailField label="Relationship" value={data.emergencyContact?.relationship} />
                  <DetailField label="Phone" value={data.emergencyContact?.phone} />
                  <DetailField label="Address" value={data.emergencyContact?.address} />
                </DetailSection>

                <DetailSection title="Consents">
                  <DetailField label="Terms of Service" value={formatDate(data.consents?.acceptedTermsAt)} />
                  <DetailField label="Privacy Policy" value={formatDate(data.consents?.acceptedPrivacyAt)} />
                  <DetailField label="Code of Conduct" value={formatDate(data.consents?.acceptedCodeOfConductAt)} />
                  <DetailField label="Good-standing declaration" value={data.consents?.declaredGoodStanding ? "Declared" : "Not declared"} />
                </DetailSection>

                <DetailSection title="Documents">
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
                </DetailSection>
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
            <RejectionReasonField
              id="driver-rejection-reason"
              audience="driver"
              value={rejectionReason}
              placeholder="e.g. Your driving licence photo is unreadable. Please upload a clearer photo."
              onChange={setRejectionReason}
            />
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
