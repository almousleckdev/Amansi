"use client";

import { useQuery } from "@tanstack/react-query";
import { Skeleton } from "@/components/ui/skeleton";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import type { VendorApplication } from "@/lib/application/vendor-application";
import { ApiError } from "@/types/api-error";
import { RejectionReasonBanner } from "./rejection-reason-banner";
import { ResubmitApplicationForm } from "./resubmit-application-form";

export function ResubmitApplicationPage() {
  const application = useQuery({
    queryKey: ["vendor-application"],
    queryFn: () => clientFetch<VendorApplication>("/api/vendor/application"),
  });

  if (application.isLoading) return <Skeleton className="h-96 w-full rounded-xl" />;
  if (application.isError || !application.data) {
    return (
      <ErrorState
        message={application.error instanceof ApiError ? application.error.message : undefined}
        onRetry={() => void application.refetch()}
      />
    );
  }

  return (
    <div className="flex flex-col gap-6">
      <RejectionReasonBanner reason={application.data.rejectionReason} />
      <ResubmitApplicationForm application={application.data} />
    </div>
  );
}
