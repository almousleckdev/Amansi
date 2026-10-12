"use client";

import { useTheme } from "next-themes";

export function ThemeProbe() {
  const { theme } = useTheme();
  return <span data-testid="theme">{theme}</span>;
}
