import type { Subscription } from "./subscription";

export type SubscriptionPage = { items: Subscription[]; page: number; size: number; total: number };
