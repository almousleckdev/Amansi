import type { LucideIcon } from "lucide-react";
import type { Permission } from "@/lib/permissions/permission";

export type NavLeaf = {
  label: string;
  href: string;
  icon: LucideIcon;
  permission?: Permission | Permission[];
};
