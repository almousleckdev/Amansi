"use client";

import { Lock } from "lucide-react";
import { EmptyState } from "@/components/feedback/empty-state";
import { useAuth } from "@/components/providers/auth-provider";
import type { VendorPermission } from "@/lib/auth/vendor-permission";

type RequirePermissionProps = {
  permission: VendorPermission;
  children: React.ReactNode;
};

export function RequirePermission({ permission, children }: RequirePermissionProps) {
  const { can } = useAuth();
  if (!can(permission)) {
    return (
      <EmptyState
        icon={Lock}
        title="You do not have access to this page"
        description="Ask the owner of the restaurant to give you access to reports and finance."
      />
    );
  }
  return <>{children}</>;
}
