import type { LucideIcon } from "lucide-react";
import {
  BarChart3,
  Bell,
  BellRing,
  Car,
  CreditCard,
  Flag,
  Globe,
  LayoutDashboard,
  Leaf,
  LifeBuoy,
  ListChecks,
  Megaphone,
  MessageSquare,
  Percent,
  Receipt,
  RotateCcw,
  Rocket,
  ScrollText,
  Settings,
  ShieldCheck,
  ShoppingCart,
  Star,
  Store,
  Tag,
  Truck,
  UserCog,
  Users,
  Utensils,
  Lightbulb,
  MapPin,
  Wallet,
} from "lucide-react";
import type { Permission } from "@/lib/permissions/permission";

export type NavLeaf = {
  label: string;
  href: string;
  icon: LucideIcon;
  permission?: Permission | Permission[];
};

export type NavGroup = {
  label: string;
  items: NavLeaf[];
};

export const NAV_TOP: NavLeaf = { label: "Dashboard", href: "/dashboard", icon: LayoutDashboard };

export const NAV_GROUPS: NavGroup[] = [
  {
    label: "Analytics",
    items: [
      { label: "Overview", href: "/analytics/overview", icon: BarChart3 },
      { label: "Sales", href: "/analytics/sales", icon: BarChart3 },
      { label: "Orders", href: "/analytics/orders", icon: ShoppingCart },
      { label: "Customers", href: "/analytics/customers", icon: Users },
      { label: "Vendors", href: "/analytics/vendors", icon: Store },
      { label: "Drivers", href: "/analytics/drivers", icon: Car },
      { label: "Deliveries", href: "/analytics/deliveries", icon: Truck },
    ],
  },
  {
    label: "Finance",
    items: [
      { label: "Transactions", href: "/finance/transactions", icon: Receipt },
      { label: "Commissions", href: "/finance/commissions", icon: Percent },
      { label: "Refunds", href: "/finance/refunds", icon: RotateCcw },
      { label: "Payouts", href: "/finance/payouts", icon: Wallet },
    ],
  },
  {
    label: "Marketplace",
    items: [
      { label: "Vendors", href: "/vendors", icon: Store, permission: "BUSINESS_READ" },
      { label: "Customers", href: "/customers", icon: Users, permission: "CUSTOMER_READ" },
      { label: "Drivers", href: "/drivers", icon: Car, permission: "DRIVER_READ" },
      { label: "Orders", href: "/orders", icon: ShoppingCart },
    ],
  },
  {
    label: "Operations",
    items: [
      { label: "Live Deliveries", href: "/delivery/live", icon: Truck },
      { label: "Delivery Tasks", href: "/delivery/tasks", icon: ListChecks },
      { label: "Service Areas", href: "/delivery/service-areas", icon: MapPin },
    ],
  },
  {
    label: "Catalog",
    items: [
      { label: "Categories", href: "/catalog/categories", icon: Tag, permission: "CATEGORY_READ" },
      { label: "Category Suggestions", href: "/catalog/category-suggestions", icon: Lightbulb, permission: "CATEGORY_SUGGESTION_REVIEW" },
      { label: "Cuisine Types", href: "/catalog/cuisine-types", icon: Utensils, permission: "CATEGORY_READ" },
      { label: "Dietary Tags", href: "/catalog/dietary-tags", icon: Leaf, permission: "CATEGORY_READ" },
    ],
  },
  {
    label: "Growth",
    items: [
      { label: "Promotions", href: "/growth/promotions", icon: Megaphone },
      { label: "Campaigns", href: "/growth/campaigns", icon: Rocket },
    ],
  },
  {
    label: "Moderation",
    items: [
      { label: "Reviews", href: "/moderation/reviews", icon: Star },
      { label: "Reports", href: "/moderation/reports", icon: Flag },
    ],
  },
  {
    label: "Communication",
    items: [
      { label: "Notifications", href: "/communication/notifications", icon: Bell },
      { label: "Support", href: "/communication/support", icon: LifeBuoy },
      { label: "Chat", href: "/communication/chat", icon: MessageSquare },
    ],
  },
  {
    label: "Administration",
    items: [
      { label: "Admin Users", href: "/administration/admin-users", icon: UserCog, permission: "ADMIN_USER_READ" },
      { label: "Roles & Permissions", href: "/administration/roles", icon: ShieldCheck, permission: "ROLE_READ" },
      { label: "Audit Logs", href: "/administration/audit-logs", icon: ScrollText, permission: "AUDIT_LOG_READ" },
    ],
  },
  {
    label: "Settings",
    items: [
      { label: "Platform", href: "/settings/platform", icon: Settings },
      { label: "Localization", href: "/settings/localization", icon: Globe },
      { label: "Payment Configuration", href: "/settings/payment-configuration", icon: CreditCard },
      { label: "Notification Configuration", href: "/settings/notification-configuration", icon: BellRing },
    ],
  },
];

export type Breadcrumb = { label: string; href: string };

export function getBreadcrumbs(pathname: string): Breadcrumb[] {
  if (pathname === NAV_TOP.href) {
    return [{ label: NAV_TOP.label, href: NAV_TOP.href }];
  }

  for (const group of NAV_GROUPS) {
    const item = group.items.find((candidate) => pathname.startsWith(candidate.href));
    if (item) {
      return [
        { label: group.label, href: item.href },
        { label: item.label, href: item.href },
      ];
    }
  }

  return [{ label: "Dashboard", href: NAV_TOP.href }];
}
