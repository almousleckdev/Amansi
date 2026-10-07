import { clientFetch } from "@/lib/api/client";
import type { CategoryRequest } from "./category-request";
import type { MenuCategory } from "./menu-category";
import type { MenuGroup } from "./menu-group";
import type { Product } from "./product";

export const PRODUCTS_KEY = ["menu", "products"] as const;
export const MENU_GROUPS_KEY = ["menu", "menu-groups"] as const;
export const MENU_CATEGORIES_KEY = ["menu", "categories"] as const;

export const fetchProducts = () => clientFetch<Product[]>("/api/menu/products");
export const fetchMenuGroups = () => clientFetch<MenuGroup[]>("/api/menu/menu-groups");
export const fetchMenuCategories = () => clientFetch<MenuCategory[]>("/api/product-categories");

export const CATEGORY_REQUESTS_KEY = ["menu", "category-requests"] as const;
export const fetchCategoryRequests = () => clientFetch<CategoryRequest[]>("/api/vendor/category-requests");
