"use client";

import { useState } from "react";
import { ViewSelect } from "@/components/filters/view-select";
import { PageHeader } from "@/components/layout/page-header";
import { PlatformFeedbackPanel } from "@/components/moderation/platform-feedback-panel";
import { ReviewReportsPanel } from "@/components/moderation/review-reports-panel";
import { REPORTS_TYPE_OPTIONS } from "@/lib/reviews/presentation";
import type { ReportsType } from "@/lib/reviews/reports-type";

export function ModerationReportsPage() {
  const [type, setType] = useState<ReportsType>("REVIEWS");
  const typeSelect = <ViewSelect label="Reports about" value={type} options={REPORTS_TYPE_OPTIONS} onChange={setType} />;

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Reports"
        description="Reviews that were reported, and the issues and ideas that customers, restaurants and riders send about Naddina."
      />
      {type === "FEEDBACK" ? (
        <PlatformFeedbackPanel key="feedback" mode="REPORTS" leading={typeSelect} />
      ) : (
        <ReviewReportsPanel key="reviews" typeSelect={typeSelect} />
      )}
    </div>
  );
}
