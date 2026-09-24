"use client";

import { useAuth } from "@/components/providers/auth-provider";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";

export default function DashboardPage() {
  const { profile } = useAuth();

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Welcome back, {profile.businessDisplayName}</h1>
        <p className="text-sm text-muted-foreground">Your restaurant&apos;s operational overview.</p>
      </div>
      <Card>
        <CardHeader>
          <CardTitle>Live operational data is not connected yet</CardTitle>
          <CardDescription>
            KPI cards, orders, and analytics will appear here once the corresponding backend modules
            (catalog, ordering, delivery) are implemented. This page never displays placeholder statistics.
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
