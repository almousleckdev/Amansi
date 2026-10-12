"use client";

import { useState } from "react";
import { ViewSelect } from "@/components/filters/view-select";
import { PageHeader } from "@/components/layout/page-header";
import { PlatformFeedbackPanel } from "@/components/moderation/platform-feedback-panel";
import { ReviewsPanel } from "@/components/moderation/reviews-panel";
import { REVIEWS_ABOUT_OPTIONS } from "@/lib/reviews/presentation";
import type { ReviewsAbout } from "@/lib/reviews/reviews-about";

export function ReviewModerationPage() {
  const [about, setAbout] = useState<ReviewsAbout>("RESTAURANT");
  const aboutSelect = <ViewSelect label="Reviews about" value={about} options={REVIEWS_ABOUT_OPTIONS} onChange={setAbout} />;

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Reviews"
        description="What customers say about restaurants and riders, and what customers, restaurants and riders say about Naddina."
      />
      {about === "PLATFORM" ? (
        <PlatformFeedbackPanel key="platform" mode="REVIEWS" leading={aboutSelect} />
      ) : (
        <ReviewsPanel key={about} about={about} aboutSelect={aboutSelect} />
      )}
    </div>
  );
}
