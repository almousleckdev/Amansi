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
import { Textarea } from "@/components/ui/textarea";
import { Label } from "@/components/ui/label";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import {
  ACTIONS_BY_STATUS,
  ACTION_COPY,
  ACTION_PERMISSIONS,
  BUSINESS_TYPE_LABELS,
  STATUS_LABELS,
} from "@/lib/vendors/presentation";
import type { VendorAction, VendorApplicationDetail, VendorApplicationLocation } from "@/lib/vendors/types";
import { ApiError } from "@/types/api";
import { VendorDocument } from "./vendor-documents";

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
      <Field label="City" value={location.city} />
      <Field label="Province" value={location.province} />
      <Field
        label="Coordinates"
        value={`${location.latitude.toFixed(5)}, ${location.longitude.toFixed(5)}`}
      />
      <Field label="Delivery radius" value={`${location.deliveryRadiusMeters} m`} />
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

  function closeConfirmation() {
    setPendingAction(null);
    setRejectionReason("");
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
        action === "reject"
          ? { method: "POST", body: { reason: rejectionReason.trim() } }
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
                {data.summary.status === "REJECTED" && data.summary.rejectionReason ? (
                  <div className="rounded-lg border border-destructive/40 bg-destructive/5 p-3 text-sm">
                    <p className="font-medium">Rejection reason</p>
                    <p className="mt-1 text-muted-foreground">{data.summary.rejectionReason}</p>
                  </div>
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

                <Section title="Business">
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
                  <Field label="Legal name" value={data.summary.legalName} />
                  <Field label="Display name" value={data.summary.displayName} />
                  <Field
                    label="Business type"
                    value={BUSINESS_TYPE_LABELS[data.summary.businessType] ?? data.summary.businessType}
                  />
                  <Field label="Phone" value={data.businessPhoneNumber} />
                  <Field label="Email" value={data.businessEmail} />
                  <Field label="Categories" value={data.categories.join(", ")} />
                  <Field label="Submitted" value={new Date(data.summary.submittedAt).toLocaleString()} />
                </Section>

                <Section title={data.locations.length === 1 ? "Location" : "Locations"}>
                  {data.locations.length === 0 ? (
                    <p className="text-sm text-muted-foreground">No location has been submitted.</p>
                  ) : (
                    <div className="flex flex-col gap-3">
                      {data.locations.map((location) => (
                        <LocationCard key={`${location.name}-${location.latitude}-${location.longitude}`} location={location} />
                      ))}
                    </div>
                  )}
                </Section>

                <Section title="Owner">
                  <Field label="Full name" value={data.owner?.fullName} />
                  <Field label="Account phone" value={data.owner?.phoneNumber} />
                  <Field label="ID type" value={data.owner?.idDocumentType?.replace("_", " ").toLowerCase()} />
                </Section>

                <Section title="Documents">
                  <div className="flex flex-col gap-4">
                    <VendorDocument label="Business registration certificate" url={data.certificateDocumentUrl} />
                    <div className="grid gap-4 sm:grid-cols-2">
                      <VendorDocument label="Owner ID (front)" url={data.owner?.idFrontUrl ?? null} />
                      <VendorDocument label="Owner ID (back)" url={data.owner?.idBackUrl ?? null} />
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
            <AlertDialogTitle>{pendingAction ? ACTION_COPY[pendingAction].title : ""}</AlertDialogTitle>
            <AlertDialogDescription>{pendingAction ? ACTION_COPY[pendingAction].description : ""}</AlertDialogDescription>
          </AlertDialogHeader>
          {pendingAction === "reject" ? (
            <div className="flex flex-col gap-2">
              <Label htmlFor="vendor-rejection-reason">Reason shown to the vendor</Label>
              <Textarea
                id="vendor-rejection-reason"
                value={rejectionReason}
                onChange={(event) => setRejectionReason(event.target.value)}
                maxLength={1000}
                rows={4}
                placeholder="e.g. The business certificate is expired. Please register again with a valid certificate."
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
