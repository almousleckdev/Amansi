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
import { ResubmissionOption } from "@/components/detail/resubmission-option";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { VendorDocument } from "@/components/vendors/vendor-documents";
import { clientFetch } from "@/lib/api/client";
import {
  DRIVER_ACTIONS_BY_STATUS,
  DRIVER_ACTIONS_REQUIRING_REASON,
  DRIVER_ACTION_COPY,
  DRIVER_ACTION_PERMISSIONS,
  DRIVER_REASON_PLACEHOLDERS,
  DRIVER_STATUS_LABELS,
  GENDER_LABELS,
  VEHICLE_LABELS,
  WORK_TYPE_LABELS,
  documentsNeededFor,
  formatBirthDate,
  labelFor,
} from "@/lib/drivers/presentation";
import type { DriverAction } from "@/lib/drivers/driver-action";
import type { DriverApplicationDetail } from "@/lib/drivers/driver-application-detail";
import { ApiError } from "@/types/api-error";

function formatDate(value: string | null | undefined): string {
  return value ? new Date(value).toLocaleString() : "Not accepted";
}

export function DriverDetailSheet({ driverId, onClose }: { driverId: string | null; onClose: () => void }) {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const [pendingAction, setPendingAction] = useState<DriverAction | null>(null);
  const [reason, setReason] = useState("");
  const [allowResubmission, setAllowResubmission] = useState(true);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["driver-application", driverId],
    queryFn: () => clientFetch<DriverApplicationDetail>(`/api/drivers/${driverId}`),
    enabled: driverId !== null,
  });

  function closeConfirmation() {
    setPendingAction(null);
    setReason("");
    setAllowResubmission(true);
  }

  const mutation = useMutation({
    mutationFn: (action: DriverAction) =>
      clientFetch(
        `/api/drivers/${driverId}/${action}`,
        DRIVER_ACTIONS_REQUIRING_REASON.has(action)
          ? { method: "POST", body: action === "reject" ? { reason: reason.trim(), allowResubmission } : { reason: reason.trim() } }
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
  const neededDocuments = documentsNeededFor(data?.vehicle?.vehicleType);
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
                  <div className="flex items-center gap-2">
                    <Badge variant={status === "APPROVED" ? "default" : "secondary"}>{DRIVER_STATUS_LABELS[status]}</Badge>
                    {data.summary.resubmissionCount > 0 ? (
                      <Badge variant="outline">
                        Resubmitted{data.summary.resubmissionCount > 1 ? ` ×${data.summary.resubmissionCount}` : ""}
                      </Badge>
                    ) : null}
                    {status === "REJECTED" && !data.summary.resubmissionAllowed ? <Badge variant="destructive">Final</Badge> : null}
                  </div>
                  <div className="flex flex-wrap justify-end gap-2">
                    {availableActions.map((action) => {
                      const copy = DRIVER_ACTION_COPY[action];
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

                {data.summary.statusReason && status !== "APPROVED" && status !== "PENDING_APPROVAL" ? (
                  <RejectionReasonNotice
                    reason={data.summary.statusReason}
                    title={status === "REJECTED" ? "Rejection reason" : "Reason recorded for this status"}
                  />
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
                  {data.summary.province ? <DetailField label="Province" value={data.summary.province} /> : null}
                  <DetailField label="Date of birth" value={formatBirthDate(data.applicant?.dateOfBirth)} />
                  <DetailField label="Work type" value={labelFor(WORK_TYPE_LABELS, data.applicant?.workType)} />
                  <DetailField label="Gender" value={labelFor(GENDER_LABELS, data.applicant?.gender)} />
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
                      {neededDocuments.registration || data.documents?.vehicleRegistrationUrl ? (
                        <VendorDocument label="Vehicle registration" url={data.documents?.vehicleRegistrationUrl ?? null} />
                      ) : null}
                      <VendorDocument label="National ID (front)" url={data.documents?.nationalIdFrontUrl ?? null} />
                      <VendorDocument label="National ID (back)" url={data.documents?.nationalIdBackUrl ?? null} />
                      {neededDocuments.licence || data.documents?.drivingLicenseFrontUrl ? (
                        <VendorDocument label="Driving licence" url={data.documents?.drivingLicenseFrontUrl ?? null} />
                      ) : null}
                      {data.documents?.drivingLicenseBackUrl ? (
                        <VendorDocument label="Driving licence (back)" url={data.documents.drivingLicenseBackUrl} />
                      ) : null}
                      {data.documents?.commercialPermitUrl ? (
                        <VendorDocument label="Commercial permit" url={data.documents.commercialPermitUrl} />
                      ) : null}
                      {data.documents?.insuranceUrl ? (
                        <VendorDocument label="Insurance" url={data.documents.insuranceUrl} />
                      ) : null}
                      {data.documents?.healthCertificateUrl ? (
                        <VendorDocument label="Health certificate" url={data.documents.healthCertificateUrl} />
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
            <AlertDialogTitle>{pendingAction ? DRIVER_ACTION_COPY[pendingAction].title : ""}</AlertDialogTitle>
            <AlertDialogDescription>
              {pendingAction ? DRIVER_ACTION_COPY[pendingAction].description : ""}
            </AlertDialogDescription>
          </AlertDialogHeader>
          {pendingAction && DRIVER_ACTIONS_REQUIRING_REASON.has(pendingAction) ? (
            <RejectionReasonField
              id="driver-status-reason"
              audience="driver"
              label={pendingAction === "delete" ? "Reason (kept in the audit log, not shown to the driver)" : undefined}
              value={reason}
              placeholder={DRIVER_REASON_PLACEHOLDERS[pendingAction] ?? ""}
              onChange={setReason}
            />
          ) : null}
          {pendingAction === "reject" ? (
            <ResubmissionOption
              id="driver-allow-resubmission"
              audience="driver"
              allow={allowResubmission}
              onChange={setAllowResubmission}
            />
          ) : null}
          <AlertDialogFooter>
            <AlertDialogCancel disabled={mutation.isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={
                mutation.isPending ||
                (pendingAction !== null && DRIVER_ACTIONS_REQUIRING_REASON.has(pendingAction) && reason.trim().length === 0)
              }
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
