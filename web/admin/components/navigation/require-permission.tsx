"use client";

import { Lock } from "lucide-react";
import { EmptyState } from "@/components/feedback/empty-state";
import { useAuth } from "@/components/providers/auth-provider";
import type { Permission } from "@/lib/permissions/permission";

type RequirePermissionProps = {
  permission: Permission;
  children: React.ReactNode;
};

export function RequirePermission({ permission, children }: RequirePermissionProps) {
  const { can } = useAuth();
  if (!can(permission)) {
    return (
      <EmptyState
        icon={Lock}
        title="You do not have access to this page"
        description="Ask a super admin to add this permission to your role."
      />
    );
  }
  return <>{children}</>;
}
