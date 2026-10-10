"use client";

import { PageHeader } from "@/components/layout/page-header";
import { ReferralListSection } from "./referral-list-section";
import { RewardPolicySection } from "./reward-policy-section";

export function ReferralsPage() {
  return (
    <div className="flex flex-1 flex-col gap-6">
      <PageHeader
        title="Referrals"
        description="Customers invite friends with a QR code. Both get a reward after the friend's first order is delivered."
      />
      <section aria-labelledby="referral-rewards" className="flex flex-col gap-3">
        <h2 id="referral-rewards" className="text-sm font-semibold">
          Rewards
        </h2>
        <RewardPolicySection />
      </section>
      <section aria-labelledby="referral-list" className="flex flex-col gap-3">
        <h2 id="referral-list" className="text-sm font-semibold">
          Referrals
        </h2>
        <ReferralListSection />
      </section>
    </div>
  );
}
