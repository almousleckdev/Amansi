import type { AdminProfile } from "@/lib/auth/admin-profile";

type NamedProfile = Pick<AdminProfile, "username" | "displayName">;

export function accountName(profile: NamedProfile): string {
  return profile.displayName ?? profile.username;
}

export function accountInitials(profile: NamedProfile): string {
  const words = accountName(profile).trim().split(/\s+/).filter(Boolean);
  const letters = words.length > 1 ? `${words[0][0]}${words[words.length - 1][0]}` : (words[0] ?? "").slice(0, 2);
  return letters.toUpperCase();
}
