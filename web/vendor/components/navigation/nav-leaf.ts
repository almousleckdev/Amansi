import type { LucideIcon } from "lucide-react";
import type { VendorPermission } from "@/lib/auth/vendor-permission";

export type NavLeaf = {
  label: string;
  href: string;
  icon: LucideIcon;
  permission?: VendorPermission;
};
