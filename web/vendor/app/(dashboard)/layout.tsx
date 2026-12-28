import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { SidebarInset, SidebarProvider } from "@/components/ui/sidebar";
import { AppSidebar } from "@/components/layout/app-sidebar";
import { AppHeader } from "@/components/layout/app-header";
import { ChatAlerts } from "@/components/chat/chat-alerts";
import { ChatProvider } from "@/components/chat/chat-provider";
import { NewOrderAlert } from "@/components/orders/new-order-alert";
import { PushManager } from "@/components/push/push-manager";
import { AuthProvider } from "@/components/providers/auth-provider";
import { loadVendorProfile } from "@/lib/auth/load-profile";
import { CHANGE_PASSWORD_PATH, REJECTED_PATH, SUSPENDED_PATH, WAITING_PATH } from "@/lib/auth/constants";

export default async function DashboardLayout({ children }: { children: React.ReactNode }) {
  const [profile, cookieStore] = await Promise.all([loadVendorProfile(), cookies()]);

  if (profile.mustChangePassword) {
    redirect(CHANGE_PASSWORD_PATH);
  }
  if (profile.businessStatus === "PENDING_REVIEW") {
    redirect(WAITING_PATH);
  }
  if (profile.businessStatus === "REJECTED") {
    redirect(REJECTED_PATH);
  }
  if (profile.businessStatus === "SUSPENDED" || profile.businessStatus === "DEACTIVATED" || profile.businessStatus === "DELETED") {
    redirect(SUSPENDED_PATH);
  }

  const sidebarDefaultOpen = cookieStore.get("sidebar_state")?.value !== "false";

  return (
    <AuthProvider profile={profile}>
      <ChatProvider selfRole="VENDOR">
        <ChatAlerts openPath="/chat" selectedParam="conversation" />
      <SidebarProvider defaultOpen={sidebarDefaultOpen}>
        <AppSidebar />
        <SidebarInset className="h-svh overflow-hidden">
          <AppHeader />
          <PushManager />
          <NewOrderAlert />
          <main className="flex min-h-0 flex-1 flex-col gap-4 overflow-y-auto p-4 md:p-6">{children}</main>
        </SidebarInset>
      </SidebarProvider>
      </ChatProvider>
    </AuthProvider>
  );
}
