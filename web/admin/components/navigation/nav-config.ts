import { UserPlus, BarChart3, Bell, BellRing, Car, CreditCard, Flag, Globe, LayoutDashboard, LifeBuoy, Megaphone, MessageSquare, Network, Percent, Receipt, RotateCcw, Rocket, ScrollText, Settings, ShieldCheck, ShoppingCart, Star, Store, Tag, Ticket, Truck, UserCog, Users, Lightbulb, MapPin, Wallet, CalendarClock } from "lucide-react";
import type { NavLeaf } from "./nav-leaf";
import type { NavGroup } from "./nav-group";
import type { Breadcrumb } from "./breadcrumb";

export const NAV_TOP: NavLeaf = { label: "Dashboard", href: "/dashboard", icon: LayoutDashboard };

export const NAV_GROUPS: NavGroup[] = [
  {
    label: "Analytics",
    items: [
      { label: "Overview", href: "/analytics/overview", icon: BarChart3, permission: "ANALYTICS_READ" },
      { label: "Sales", href: "/analytics/sales", icon: BarChart3, permission: "ANALYTICS_READ" },
    ],
  },
  {
    label: "Finance",
    items: [
      { label: "Transactions", href: "/finance/transactions", icon: Receipt, permission: "FINANCE_READ" },
      { label: "Commissions", href: "/finance/commissions", icon: Percent, permission: "FINANCE_READ" },
      { label: "Refunds", href: "/finance/refunds", icon: RotateCcw, permission: "FINANCE_READ" },
      { label: "Payouts", href: "/finance/payouts", icon: Wallet, permission: "FINANCE_READ" },
      { label: "Subscriptions", href: "/finance/subscriptions", icon: CalendarClock, permission: "SUBSCRIPTION_READ" },
    ],
  },
  {
    label: "Marketplace",
    items: [
      { label: "Vendors", href: "/vendors", icon: Store, permission: "BUSINESS_READ" },
      { label: "Customers", href: "/customers", icon: Users, permission: "CUSTOMER_READ" },
      { label: "Drivers", href: "/drivers", icon: Car, permission: "DRIVER_READ" },
      { label: "Orders", href: "/orders", icon: ShoppingCart, permission: "ORDER_READ" },
      { label: "Deliveries", href: "/deliveries", icon: Truck, permission: "DELIVERY_READ" },
    ],
  },
  {
    label: "Operations",
    items: [
      { label: "Live Deliveries", href: "/delivery/live", icon: Truck, permission: "DELIVERY_READ" },
      { label: "Service Areas", href: "/delivery/service-areas", icon: MapPin, permission: "BUSINESS_READ" },
    ],
  },
  {
    label: "Catalog",
    items: [
      { label: "Categories", href: "/catalog/categories", icon: Network, permission: "CATEGORY_READ" },
      { label: "Product Categories", href: "/catalog/product-categories", icon: Tag, permission: "CATEGORY_READ" },
      { label: "Category Suggestions", href: "/catalog/category-suggestions", icon: Lightbulb, permission: "CATEGORY_SUGGESTION_REVIEW" },
    ],
  },
  {
    label: "Growth",
    items: [
      { label: "Promotions", href: "/growth/promotions", icon: Megaphone, permission: "PROMOTION_READ" },
      { label: "Coupons", href: "/growth/coupons", icon: Ticket, permission: "PROMOTION_READ" },
      { label: "Campaigns", href: "/growth/campaigns", icon: Rocket, permission: "PROMOTION_READ" },
      { label: "Referrals", href: "/growth/referrals", icon: UserPlus, permission: "REFERRAL_READ" },
    ],
  },
  {
    label: "Moderation",
    items: [
      { label: "Reviews", href: "/moderation/reviews", icon: Star, permission: "REVIEW_READ" },
      { label: "Reports", href: "/moderation/reports", icon: Flag, permission: "REVIEW_READ" },
    ],
  },
  {
    label: "Communication",
    items: [
      { label: "Notifications", href: "/communication/notifications", icon: Bell },
      { label: "Support", href: "/communication/support", icon: LifeBuoy, permission: "SUPPORT_READ" },
      { label: "Chat", href: "/communication/chat", icon: MessageSquare, permission: "SUPPORT_READ" },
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
      { label: "Platform Rules", href: "/settings/platform", icon: Settings, permission: "FINANCE_READ" },
      { label: "Localization", href: "/settings/localization", icon: Globe },
      { label: "Payment Configuration", href: "/settings/payment-configuration", icon: CreditCard, permission: "FINANCE_READ" },
      { label: "Notification Configuration", href: "/settings/notification-configuration", icon: BellRing },
    ],
  },
];

const ACCOUNT_PAGES = [
  { label: "Profile", href: "/profile" },
  { label: "Settings", href: "/settings" },
];

export function getBreadcrumbs(pathname: string): Breadcrumb[] {
  if (pathname === NAV_TOP.href) {
    return [{ label: NAV_TOP.label, href: NAV_TOP.href }];
  }

  const accountPage = ACCOUNT_PAGES.find((page) => pathname === page.href);
  if (accountPage) {
    return [
      { label: "Account", href: accountPage.href },
      { label: accountPage.label, href: accountPage.href },
    ];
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
