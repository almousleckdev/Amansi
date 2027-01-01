import type { CampaignForm } from "./campaign-form";
import { optionalNumber, toIso } from "./form";
import { giftTermsBody, giftTermsProblem } from "./gift-form";

export function campaignProblem(form: CampaignForm): string | null {
  if (form.name.trim() === "") return "Give the campaign a name.";
  if (form.headline.trim() !== "" && form.feastId === "") return "Choose the event whose restaurants the banner shows.";
  if (form.validFrom === "" || form.validUntil === "") return "Choose when the campaign starts and ends.";
  if (new Date(form.validUntil) <= new Date(form.validFrom)) return "The campaign must end after it starts.";
  return giftTermsProblem(form.coupon);
}

export function campaignBody(form: CampaignForm) {
  return {
    name: form.name.trim(),
    objective: form.objective.trim() === "" ? null : form.objective.trim(),
    budget: optionalNumber(form.budget),
    headline: form.headline.trim() === "" ? null : form.headline.trim(),
    feastId: form.feastId === "" ? null : form.feastId,
    coupon: giftTermsBody(form.coupon),
    validFrom: toIso(form.validFrom),
    validUntil: toIso(form.validUntil),
  };
}
