"use client";

import { useSyncExternalStore } from "react";
import { useTheme } from "next-themes";
import { Monitor, Moon, Sun } from "lucide-react";
import { ChangePasswordForm } from "@/components/account/change-password-form";
import { cn } from "@/lib/utils";

const THEME_OPTIONS = [
  { value: "light", label: "Light", icon: Sun },
  { value: "dark", label: "Dark", icon: Moon },
  { value: "system", label: "System", icon: Monitor },
] as const;

const subscribe = () => () => undefined;

export function SettingsPage() {
  const { theme, setTheme } = useTheme();
  const isMounted = useSyncExternalStore(
    subscribe,
    () => true,
    () => false,
  );

  return (
    <div className="flex max-w-2xl flex-1 flex-col gap-6">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Settings</h1>
        <p className="text-sm text-muted-foreground">Preferences for how the dashboard looks and how your account is secured.</p>
      </div>

      <section className="rounded-lg border p-4">
        <h2 className="mb-1 text-xs font-semibold tracking-wide text-muted-foreground uppercase">Appearance</h2>
        <p className="mb-4 text-sm text-muted-foreground">Choose a theme for this device.</p>
        <div className="grid grid-cols-3 gap-2">
          {THEME_OPTIONS.map((option) => (
            <button
              key={option.value}
              type="button"
              onClick={() => setTheme(option.value)}
              aria-pressed={isMounted && theme === option.value}
              className={cn(
                "flex flex-col items-center gap-2 rounded-lg border p-4 text-sm transition-colors hover:bg-muted",
                isMounted && theme === option.value && "border-primary bg-primary/5 font-medium",
              )}
            >
              <option.icon className="size-5" />
              {option.label}
            </button>
          ))}
        </div>
      </section>

      <section className="rounded-lg border p-4">
        <h2 className="mb-4 text-xs font-semibold tracking-wide text-muted-foreground uppercase">Security</h2>
        <ChangePasswordForm />
      </section>

      <section className="rounded-lg border border-dashed p-4">
        <h2 className="mb-1 text-xs font-semibold tracking-wide text-muted-foreground uppercase">Notifications</h2>
        <p className="text-sm text-muted-foreground">
          Notification preferences are coming soon. They will appear here once order and account notifications are available.
        </p>
      </section>
    </div>
  );
}
