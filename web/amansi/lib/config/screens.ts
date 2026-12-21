import type { ScreenImage } from "./screen-image";

export const SCREENS = {
  customerHome: { src: "/customer/hero.png", width: 1040, height: 1160 },
  customerMenu: { src: "/customer/phones-menu.png", width: 1168, height: 1434 },
  customerTracking: { src: "/customer/phones-tracking.png", width: 1168, height: 1434 },
  customerChat: { src: "/customer/phone-chat.png", width: 701, height: 1440 },
  riderMap: { src: "/rider/phones-map.png", width: 1165, height: 1431 },
  riderEarnings: { src: "/rider/phones-earnings.png", width: 1857, height: 1440 },
  vendorDashboard: { src: "/vendor/panel-browser.png", width: 1890, height: 1067 },
  customerAbout: { src: "/customer/img1.png", width: 1920, height: 1440 },
  customerSupport: { src: "/customer/img3.png", width: 1920, height: 1440 },
  customerApply: { src: "/customer/img.png", width: 1920, height: 1440 },
  vendorLaptop: { src: "/vendor/laptop-open.png", width: 1880, height: 1138 },
} as const satisfies Record<string, ScreenImage>;
