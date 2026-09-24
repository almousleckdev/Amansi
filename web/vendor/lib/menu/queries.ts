import { clientFetch } from "@/lib/api/client";
import type { MenuCategory, MenuGroup, Product } from "./types";

export const PRODUCTS_KEY = ["menu", "products"] as const;
export const MENU_GROUPS_KEY = ["menu", "menu-groups"] as const;
export const MENU_CATEGORIES_KEY = ["menu", "categories"] as const;

export const fetchProducts = () => clientFetch<Product[]>("/api/menu/products");
export const fetchMenuGroups = () => clientFetch<MenuGroup[]>("/api/menu/menu-groups");
export const fetchMenuCategories = () => clientFetch<MenuCategory[]>("/api/categories?kind=MENU");
