import { MessageSquare, Bell, CalendarCheck, Boxes, Clock, History, LayoutDashboard, LifeBuoy, ListOrdered, MapPin, Megaphone, Percent, Receipt, Settings, ShoppingBag, ShoppingCart, SlidersHorizontal, Star, Store, Tag, Ticket, Truck, UserCog, Users, Wallet, BarChart3, CalendarClock } from "lucide-react";
import type { NavLeaf } from "./nav-leaf";
import type { NavGroup } from "./nav-group";
import type { Breadcrumb } from "./breadcrumb";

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
      { label: "Subscription", href: "/finance/subscription", icon: CalendarClock, permission: "FINANCE_READ" },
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
      { label: "Promotions", href: "/promotions/offers", icon: Percent, permission: "PROMOTION_READ" },
      { label: "Coupons", href: "/promotions/coupons", icon: Ticket, permission: "PROMOTION_READ" },
      { label: "Campaigns", href: "/promotions/campaigns", icon: Megaphone, permission: "PROMOTION_READ" },
    ],
  },
  {
    label: "Reviews",
    items: [{ label: "Customer Reviews", href: "/reviews", icon: Star, permission: "REVIEW_READ" }],
  },
  {
    label: "General",
    items: [
      { label: "Messages", href: "/chat", icon: MessageSquare },
      { label: "Notifications", href: "/notifications", icon: Bell },
      { label: "Support", href: "/support", icon: LifeBuoy },
      { label: "Settings", href: "/settings", icon: Settings },
    ],
  },
];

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
