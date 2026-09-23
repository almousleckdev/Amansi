"use client";

import { useAuth } from "@/components/providers/auth-provider";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";

export default function DashboardPage() {
  const { profile } = useAuth();

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Welcome back, {profile.username}</h1>
        <p className="text-sm text-muted-foreground">Platform-wide operational overview.</p>
      </div>
      <Card>
        <CardHeader>
          <CardTitle>Live operational data is not connected yet</CardTitle>
          <CardDescription>
            KPI cards, analytics, and operational widgets will appear here once the corresponding backend
            modules (orders, payments, delivery) are implemented. This page never displays placeholder
            statistics.
          </CardDescription>
        </CardHeader>
        <CardContent className="text-sm text-muted-foreground">
          You are signed in with {profile.permissions.length} granted permission
          {profile.permissions.length === 1 ? "" : "s"}.
        </CardContent>
      </Card>
    </div>
  );
}
