"use client";

import { createContext, useCallback, useContext, useMemo, useState } from "react";
import { useRouter } from "next/navigation";
import { clientFetch } from "@/lib/api/client";
import { LOGIN_PATH } from "@/lib/auth/constants";
import type { AdminProfile } from "@/lib/auth/admin-profile";
import type { Permission } from "@/lib/permissions/permission";
import { hasPermission } from "@/lib/permissions/has-permission";

type AuthContextValue = {
  profile: AdminProfile;
  can: (required?: Permission | Permission[]) => boolean;
  logout: () => Promise<void>;
  isLoggingOut: boolean;
};

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ profile, children }: { profile: AdminProfile; children: React.ReactNode }) {
  const router = useRouter();
  const [isLoggingOut, setIsLoggingOut] = useState(false);

  const can = useCallback(
    (required?: Permission | Permission[]) => hasPermission(profile.permissions, required),
    [profile.permissions],
  );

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
    () => ({ profile, can, logout, isLoggingOut }),
    [profile, can, logout, isLoggingOut],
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
