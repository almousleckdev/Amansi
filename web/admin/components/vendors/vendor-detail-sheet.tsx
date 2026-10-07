"use client";

import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { ExternalLink, Loader2 } from "lucide-react";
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
import { clientFetch } from "@/lib/api/client";
import {
  ACTIONS_BY_STATUS,
  ACTION_COPY,
  ACTION_PERMISSIONS,
  REASON_ACTIONS,
  REASON_PROMPTS,
  BUSINESS_TYPE_LABELS,
  STATUS_LABELS,
} from "@/lib/vendors/presentation";
import type { VendorAction } from "@/lib/vendors/vendor-action";
import type { VendorApplicationDetail } from "@/lib/vendors/vendor-application-detail";
import type { VendorApplicationLocation } from "@/lib/vendors/vendor-application-location";
import { ApiError } from "@/types/api-error";
import { VendorDocument } from "./vendor-documents";

const DAY_LABELS: Record<string, string> = {
  MONDAY: "Mon",
  TUESDAY: "Tue",
  WEDNESDAY: "Wed",
  THURSDAY: "Thu",
  FRIDAY: "Fri",
  SATURDAY: "Sat",
  SUNDAY: "Sun",
};

function LocationCard({ location }: { location: VendorApplicationLocation }) {
  const mapUrl = `https://www.google.com/maps?q=${location.latitude},${location.longitude}`;
  return (
    <div className="rounded-lg border p-3">
      <div className="mb-2 flex items-start justify-between gap-3">
        <div>
          <p className="font-medium">{location.name}</p>
          <p className="text-sm text-muted-foreground">{location.address}</p>
        </div>
        <a
          href={mapUrl}
          target="_blank"
          rel="noopener noreferrer"
          className="flex shrink-0 items-center gap-1 text-sm text-primary hover:underline"
        >
          <ExternalLink className="size-3.5" />
          View on map
        </a>
      </div>
      <DetailField label="City" value={location.city} />
      <DetailField label="Province" value={location.province} />
      <DetailField
        label="Coordinates"
        value={`${location.latitude.toFixed(5)}, ${location.longitude.toFixed(5)}`}
      />
      <DetailField label="Delivery radius" value={`${location.deliveryRadiusMeters} m`} />
      <div className="mt-2 grid grid-cols-[auto_1fr] gap-x-4 gap-y-1 text-sm">
        {location.openingHours.map((day) => (
          <div key={day.dayOfWeek} className="contents">
            <span className="text-muted-foreground">{DAY_LABELS[day.dayOfWeek] ?? day.dayOfWeek}</span>
            <span className="font-medium">
              {day.opensAt.slice(0, 5)} – {day.closesAt.slice(0, 5)}
              {day.closesAt < day.opensAt ? " (next day)" : ""}
            </span>
          </div>
        ))}
      </div>
    </div>
  );
}

export function VendorDetailSheet({ businessId, onClose }: { businessId: string | null; onClose: () => void }) {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const [pendingAction, setPendingAction] = useState<VendorAction | null>(null);
  const [rejectionReason, setRejectionReason] = useState("");
  const [allowResubmission, setAllowResubmission] = useState(true);

  function closeConfirmation() {
    setPendingAction(null);
    setRejectionReason("");
    setAllowResubmission(true);
  }

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["vendor-application", businessId],
    queryFn: () => clientFetch<VendorApplicationDetail>(`/api/vendors/${businessId}`),
    enabled: businessId !== null,
  });

  const mutation = useMutation({
    mutationFn: (action: VendorAction) =>
      clientFetch(
        `/api/vendors/${businessId}/${action}`,
        REASON_ACTIONS.has(action)
          ? {
              method: "POST",
              body: action === "reject" ? { reason: rejectionReason.trim(), allowResubmission } : { reason: rejectionReason.trim() },
            }
          : { method: "POST" },
      ),
    onSuccess: async () => {
      toast.success("Status updated.");
      closeConfirmation();
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: ["vendor-applications"] }),
        queryClient.invalidateQueries({ queryKey: ["vendor-application", businessId] }),
      ]);
    },
    onError: (mutationError) => {
      toast.error(mutationError instanceof ApiError ? mutationError.message : "Could not update the status.");
      closeConfirmation();
    },
  });

  const reasonPrompt = pendingAction ? REASON_PROMPTS[pendingAction] : undefined;

  const availableActions = data
    ? ACTIONS_BY_STATUS[data.summary.status].filter((action) => can(ACTION_PERMISSIONS[action]))
    : [];

  return (
    <>
      <Sheet open={businessId !== null} onOpenChange={(open) => !open && onClose()}>
        <SheetContent className="w-full overflow-y-auto sm:max-w-2xl">
          <SheetHeader>
            <SheetTitle>{data ? data.summary.displayName : "Vendor application"}</SheetTitle>
            <SheetDescription>{data ? data.summary.legalName : "Loading application details…"}</SheetDescription>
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
              <ErrorState
                message={error instanceof ApiError ? error.message : undefined}
                onRetry={() => void refetch()}
              />
            ) : null}

            {data ? (
              <>
                {data.summary.resubmissionCount > 0 || (data.summary.status === "REJECTED" && !data.summary.resubmissionAllowed) ? (
                  <div className="flex items-center gap-2">
                    {data.summary.resubmissionCount > 0 ? (
                      <Badge variant="outline">
                        Resubmitted{data.summary.resubmissionCount > 1 ? ` ×${data.summary.resubmissionCount}` : ""}
                      </Badge>
                    ) : null}
                    {data.summary.status === "REJECTED" && !data.summary.resubmissionAllowed ? (
                      <Badge variant="destructive">Final</Badge>
                    ) : null}
                  </div>
                ) : null}
                {data.summary.status === "REJECTED" && data.summary.rejectionReason ? (
                  <RejectionReasonNotice reason={data.summary.rejectionReason} />
                ) : null}
                {data.summary.statusReason && ["SUSPENDED", "DEACTIVATED", "DELETED"].includes(data.summary.status) ? (
                  <RejectionReasonNotice reason={data.summary.statusReason} title="Status reason" />
                ) : null}
                <div className="flex items-center justify-between gap-3">
                  <Badge variant={data.summary.status === "ACTIVE" ? "default" : "secondary"}>
                    {STATUS_LABELS[data.summary.status]}
                  </Badge>
                  <div className="flex flex-wrap justify-end gap-2">
                    {availableActions.map((action) => (
                      <Button
                        key={action}
                        size="sm"
                        variant={ACTION_COPY[action].destructive ? "outline" : "default"}
                        onClick={() => setPendingAction(action)}
                      >
                        {ACTION_COPY[action].label}
                      </Button>
                    ))}
                  </div>
                </div>

                <DetailSection title="Business">
                  {data.logoUrl ? (
                    <div className="mb-3 flex items-center gap-3">
                      {/* eslint-disable-next-line @next/next/no-img-element */}
                      <img
                        src={data.logoUrl}
                        alt={`${data.summary.displayName} logo`}
                        className="size-16 rounded-lg border bg-background object-contain"
                      />
                      <span className="text-sm text-muted-foreground">Business logo</span>
                    </div>
                  ) : null}
                  <DetailField label="Legal name" value={data.summary.legalName} />
                  <DetailField label="Display name" value={data.summary.displayName} />
                  <DetailField
                    label="Business type"
                    value={BUSINESS_TYPE_LABELS[data.summary.businessType] ?? data.summary.businessType}
                  />
                  <DetailField label="Phone" value={data.businessPhoneNumber} />
                  <DetailField label="Email" value={data.businessEmail} />
                  <DetailField label="Categories" value={data.categories.join(", ")} />
                  <DetailField label="Submitted" value={new Date(data.summary.submittedAt).toLocaleString()} />
                </DetailSection>

                <DetailSection title={data.locations.length === 1 ? "Location" : "Locations"}>
                  {data.locations.length === 0 ? (
                    <p className="text-sm text-muted-foreground">No location has been submitted.</p>
                  ) : (
                    <div className="flex flex-col gap-3">
                      {data.locations.map((location) => (
                        <LocationCard key={`${location.name}-${location.latitude}-${location.longitude}`} location={location} />
                      ))}
                    </div>
                  )}
                </DetailSection>

                <DetailSection title="Owner">
                  <DetailField label="Full name" value={data.owner?.fullName} />
                  <DetailField label="Account phone" value={data.owner?.phoneNumber} />
                  <DetailField label="ID type" value={data.owner?.idDocumentType?.replace("_", " ").toLowerCase()} />
                </DetailSection>

                <DetailSection title="Documents">
                  <div className="flex flex-col gap-4">
                    <VendorDocument label="Business registration certificate" url={data.certificateDocumentUrl} />
                    <div className="grid gap-4 sm:grid-cols-2">
                      <VendorDocument label="Owner ID (front)" url={data.owner?.idFrontUrl ?? null} />
                      <VendorDocument label="Owner ID (back)" url={data.owner?.idBackUrl ?? null} />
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
            <AlertDialogTitle>{pendingAction ? ACTION_COPY[pendingAction].title : ""}</AlertDialogTitle>
            <AlertDialogDescription>{pendingAction ? ACTION_COPY[pendingAction].description : ""}</AlertDialogDescription>
          </AlertDialogHeader>
          {reasonPrompt ? (
            <RejectionReasonField
              id="vendor-status-reason"
              audience="vendor"
              label={reasonPrompt.label}
              value={rejectionReason}
              placeholder={reasonPrompt.placeholder}
              onChange={setRejectionReason}
            />
          ) : null}
          {pendingAction === "reject" ? (
            <ResubmissionOption
              id="vendor-allow-resubmission"
              audience="vendor"
              allow={allowResubmission}
              onChange={setAllowResubmission}
            />
          ) : null}
          <AlertDialogFooter>
            <AlertDialogCancel disabled={mutation.isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={mutation.isPending || (pendingAction !== null && REASON_ACTIONS.has(pendingAction) && rejectionReason.trim().length === 0)}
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
