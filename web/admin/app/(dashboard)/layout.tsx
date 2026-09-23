import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { SidebarInset, SidebarProvider } from "@/components/ui/sidebar";
import { AppSidebar } from "@/components/layout/app-sidebar";
import { AppHeader } from "@/components/layout/app-header";
import { AuthProvider } from "@/components/providers/auth-provider";
import { apiFetch } from "@/lib/api/server";
import { LOGIN_PATH } from "@/lib/auth/constants";
import type { AdminProfile } from "@/lib/auth/types";
import { ApiError } from "@/types/api";

async function loadProfile(): Promise<AdminProfile> {
  try {
    return await apiFetch<AdminProfile>("/api/v1/admin/users/me");
  } catch (error) {
    if (error instanceof ApiError && (error.status === 401 || error.status === 403)) {
      redirect(LOGIN_PATH);
    }
    throw error;
  }
}

export default async function DashboardLayout({ children }: { children: React.ReactNode }) {
  const [profile, cookieStore] = await Promise.all([loadProfile(), cookies()]);
  const sidebarDefaultOpen = cookieStore.get("sidebar_state")?.value !== "false";

  return (
    <AuthProvider profile={profile}>
      <SidebarProvider defaultOpen={sidebarDefaultOpen}>
        <AppSidebar />
        <SidebarInset>
          <AppHeader />
          <main className="flex flex-1 flex-col gap-4 p-4 md:p-6">{children}</main>
        </SidebarInset>
      </SidebarProvider>
    </AuthProvider>
  );
}
