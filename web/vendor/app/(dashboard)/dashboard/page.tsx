"use client";

import { useAuth } from "@/components/providers/auth-provider";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { LiveOrderSummary } from "@/components/orders/live-order-summary";

export default function DashboardPage() {
  const { profile } = useAuth();

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Welcome back, {profile.businessDisplayName}</h1>
        <p className="text-sm text-muted-foreground">Your restaurant&apos;s operational overview.</p>
      </div>
      <LiveOrderSummary />
      <Card>
        <CardHeader>
          <CardTitle>Sales and delivery analytics are not available yet</CardTitle>
          <CardDescription>
            Revenue, customer and delivery figures will appear here once those backend modules are implemented.
            This page never displays placeholder statistics.
          </CardDescription>
        </CardHeader>
        <CardContent className="text-sm text-muted-foreground">
          Signed in as {profile.role.charAt(0) + profile.role.slice(1).toLowerCase()} of{" "}
          {profile.businessDisplayName}.
        </CardContent>
      </Card>
    </div>
  );
}
