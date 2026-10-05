import type { LucideIcon } from "lucide-react";
import type { VendorPermission } from "@/lib/auth/types";
import {
  Bell,
  CalendarCheck,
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
  permission?: VendorPermission;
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
      { label: "Sales", href: "/analytics/sales", icon: BarChart3, permission: "FINANCE_READ" },
      { label: "Customers", href: "/analytics/customers", icon: Users, permission: "FINANCE_READ" },
    ],
  },
  {
    label: "Finance",
    items: [
      { label: "Transactions", href: "/finance/transactions", icon: Receipt, permission: "FINANCE_READ" },
      { label: "Earnings", href: "/finance/earnings", icon: Wallet, permission: "FINANCE_READ" },
      { label: "Payouts", href: "/finance/payouts", icon: ListOrdered, permission: "FINANCE_READ" },
    ],
  },
  {
    label: "Orders",
    items: [
      { label: "All Orders", href: "/orders/all", icon: ShoppingCart, permission: "ORDER_READ" },
      { label: "Active Orders", href: "/orders/active", icon: Clock, permission: "ORDER_READ" },
      { label: "Order History", href: "/orders/history", icon: History, permission: "ORDER_READ" },
    ],
  },
  {
    label: "Bookings",
    items: [{ label: "Table Bookings", href: "/bookings", icon: CalendarCheck, permission: "BOOKING_READ" }],
  },
  {
    label: "Restaurant",
    items: [
      { label: "Business Profile", href: "/restaurant/profile", icon: Store },
      { label: "Locations", href: "/restaurant/locations", icon: MapPin, permission: "LOCATION_READ" },
      { label: "Opening Hours", href: "/restaurant/hours", icon: Clock, permission: "LOCATION_READ" },
      { label: "Staff", href: "/restaurant/staff", icon: UserCog, permission: "STAFF_READ" },
    ],
  },
  {
    label: "Menu",
    items: [
      { label: "Menu Groups", href: "/menu/groups", icon: Boxes, permission: "MENU_READ" },
      { label: "Products", href: "/menu/products", icon: ShoppingBag, permission: "MENU_READ" },
      { label: "Categories", href: "/menu/categories", icon: Tag, permission: "MENU_READ" },
      { label: "Options / Add-ons", href: "/menu/options", icon: SlidersHorizontal, permission: "MENU_READ" },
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

  if (pathname === "/profile") {
    return [{ label: "Profile", href: "/profile" }];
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
