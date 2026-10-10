"use client";

import { createContext, useCallback, useContext, useMemo, useState } from "react";
import { useRouter } from "next/navigation";
import { clientFetch } from "@/lib/api/client";
import { LOGIN_PATH } from "@/lib/auth/constants";
import type { VendorPermission } from "@/lib/auth/vendor-permission";
import type { VendorProfile } from "@/lib/auth/vendor-profile";
import type { VendorStaffRole } from "@/lib/auth/vendor-staff-role";

type AuthContextValue = {
  profile: VendorProfile;
  hasRole: (allowed: VendorStaffRole | VendorStaffRole[]) => boolean;
  can: (permission: VendorPermission) => boolean;
  logout: () => Promise<void>;
  isLoggingOut: boolean;
};

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ profile, children }: { profile: VendorProfile; children: React.ReactNode }) {
  const router = useRouter();
  const [isLoggingOut, setIsLoggingOut] = useState(false);

  const hasRole = useCallback(
    (allowed: VendorStaffRole | VendorStaffRole[]) => {
      const list = Array.isArray(allowed) ? allowed : [allowed];
      return list.includes(profile.role);
    },
    [profile.role],
  );

  const can = useCallback((permission: VendorPermission) => profile.permissions.includes(permission), [profile.permissions]);

  const logout = useCallback(async () => {
    setIsLoggingOut(true);
    try {
      await import("@/lib/push/web-push").then(({ disablePush }) => disablePush()).catch(() => undefined);
      await clientFetch("/api/auth/logout", { method: "POST" });
    } finally {
      router.push(LOGIN_PATH);
      router.refresh();
    }
  }, [router]);

  const value = useMemo<AuthContextValue>(
    () => ({ profile, hasRole, can, logout, isLoggingOut }),
    [profile, hasRole, can, logout, isLoggingOut],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthContextValue {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error("useAuth must be used within an AuthProvider");
  }
  return context;
}
