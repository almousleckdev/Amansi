import type { LucideIcon } from "lucide-react";
import {
  Bell,
  Boxes,
  Clock,
  History,
  LayoutDashboard,
  LifeBuoy,
  ListOrdered,
  MapPin,
  Percent,
  Receipt,
  Settings,
  ShoppingBag,
  ShoppingCart,
  SlidersHorizontal,
  Star,
  Store,
  Tag,
  Ticket,
  Truck,
  UserCog,
  Users,
  Wallet,
  BarChart3,
} from "lucide-react";

export type NavLeaf = {
  label: string;
  href: string;
  icon: LucideIcon;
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
      { label: "Sales", href: "/analytics/sales", icon: BarChart3 },
      { label: "Orders", href: "/analytics/orders", icon: ShoppingCart },
      { label: "Products", href: "/analytics/products", icon: ShoppingBag },
      { label: "Customers", href: "/analytics/customers", icon: Users },
    ],
  },
  {
    label: "Finance",
    items: [
      { label: "Transactions", href: "/finance/transactions", icon: Receipt },
      { label: "Earnings", href: "/finance/earnings", icon: Wallet },
      { label: "Payouts", href: "/finance/payouts", icon: ListOrdered },
    ],
  },
  {
    label: "Orders",
    items: [
      { label: "All Orders", href: "/orders/all", icon: ShoppingCart },
      { label: "Active Orders", href: "/orders/active", icon: Clock },
      { label: "Order History", href: "/orders/history", icon: History },
    ],
  },
  {
    label: "Restaurant",
    items: [
      { label: "Business Profile", href: "/restaurant/profile", icon: Store },
      { label: "Locations", href: "/restaurant/locations", icon: MapPin },
      { label: "Opening Hours", href: "/restaurant/hours", icon: Clock },
      { label: "Staff", href: "/restaurant/staff", icon: UserCog },
    ],
  },
  {
    label: "Menu",
    items: [
      { label: "Menu Groups", href: "/menu/groups", icon: Boxes },
      { label: "Products", href: "/menu/products", icon: ShoppingBag },
      { label: "Categories", href: "/menu/categories", icon: Tag },
      { label: "Options / Add-ons", href: "/menu/options", icon: SlidersHorizontal },
    ],
  },
  {
    label: "Delivery",
    items: [
      { label: "Delivery Settings", href: "/delivery/settings", icon: Truck },
      { label: "Delivery History", href: "/delivery/history", icon: History },
    ],
  },
  {
    label: "Promotions",
    items: [
      { label: "Promotions", href: "/promotions/campaigns", icon: Percent },
      { label: "Coupons", href: "/promotions/coupons", icon: Ticket },
    ],
  },
  {
    label: "Reviews",
    items: [{ label: "Customer Reviews", href: "/reviews", icon: Star }],
  },
  {
    label: "General",
    items: [
      { label: "Notifications", href: "/notifications", icon: Bell },
      { label: "Support", href: "/support", icon: LifeBuoy },
      { label: "Settings", href: "/settings", icon: Settings },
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

const ALL_HREFS = [NAV_TOP, ...NAV_GROUPS.flatMap((group) => group.items)].map((item) => item.href);

export function isKnownRoute(pathname: string): boolean {
  return ALL_HREFS.some((href) => pathname === href || pathname.startsWith(`${href}/`));
}
