"use client";

import { useWatch } from "react-hook-form";
import { closesNextDay } from "@/lib/apply/vendor/closes-next-day";
import type { DayHours } from "@/lib/apply/vendor/day-hours";
import { ReviewRow } from "./review-row";
import { ReviewSection } from "./review-section";
import type { VendorStepProps } from "./vendor-step-props";

const EMPTY = "—";
const COORDINATE_DIGITS = 5;

export function VendorReviewStep({ copy, form }: VendorStepProps) {
  const values = useWatch({ control: form.control });
  const { review } = copy.vendor;
  const openDays = (values.openingHours ?? []).filter((day): day is DayHours => Boolean(day?.isOpen && day.day));
  const hours = openDays
    .map((day) => `${copy.days[day.day].slice(0, 3)} ${day.opensAt}–${day.closesAt}${closesNextDay(day.opensAt, day.closesAt) ? " (+1)" : ""}`)
    .join(" · ");
  const coordinates =
    typeof values.latitude === "number" && typeof values.longitude === "number"
      ? `${values.latitude.toFixed(COORDINATE_DIGITS)}, ${values.longitude.toFixed(COORDINATE_DIGITS)}`
      : EMPTY;

  return (
    <section className="space-y-5">
      <ReviewSection title={review.business}>
        <ReviewRow label={review.legalName} value={values.legalName ?? EMPTY} />
        <ReviewRow label={review.displayName} value={values.displayName ?? EMPTY} />
        <ReviewRow label={review.phone} value={values.businessPhoneNumber ?? EMPTY} />
        <ReviewRow label={review.email} value={values.businessEmail ?? EMPTY} />
        <ReviewRow label={review.type} value={values.businessType ? copy.businessTypes[values.businessType] : EMPTY} />
        <ReviewRow label={review.extraCategories} value={String(values.categoryIds?.length ?? 0)} />
        <ReviewRow label={review.suggested} value={values.suggestedCategories?.join(", ") || EMPTY} />
      </ReviewSection>
      <ReviewSection title={review.location}>
        <ReviewRow label={review.locationName} value={values.locationName ?? EMPTY} />
        <ReviewRow label={review.address} value={values.address ?? EMPTY} />
        <ReviewRow label={review.city} value={values.city ?? EMPTY} />
        <ReviewRow label={review.province} value={values.province ?? EMPTY} />
        <ReviewRow label={review.coordinates} value={coordinates} />
        <ReviewRow label={review.radius} value={`${values.deliveryRadiusMeters ?? EMPTY} m`} />
        <ReviewRow label={review.hours} value={hours || EMPTY} />
      </ReviewSection>
      <ReviewSection title={review.ownerDocuments}>
        <ReviewRow label={review.ownerName} value={values.ownerFullName ?? EMPTY} />
        <ReviewRow label={review.idType} value={values.ownerIdDocumentType ? copy.vendor.owner.types[values.ownerIdDocumentType] : EMPTY} />
        <ReviewRow label={review.logo} value={values.logo?.name ?? EMPTY} />
        <ReviewRow label={review.certificate} value={values.certificate?.name ?? EMPTY} />
        <ReviewRow label={review.idFront} value={values.ownerIdFront?.name ?? EMPTY} />
        <ReviewRow label={review.idBack} value={values.ownerIdBack?.name ?? EMPTY} />
      </ReviewSection>
      <p className="text-sm text-muted">{review.confirm}</p>
    </section>
  );
}
