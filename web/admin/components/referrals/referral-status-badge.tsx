import { Badge } from "@/components/ui/badge";
import { REFERRAL_STATUS_LABELS, referralStatusVariant } from "@/lib/referrals/presentation";
import type { ReferralStatus } from "@/lib/referrals/referral-status";

export function ReferralStatusBadge({ status }: { status: ReferralStatus }) {
  return <Badge variant={referralStatusVariant(status)}>{REFERRAL_STATUS_LABELS[status]}</Badge>;
}
