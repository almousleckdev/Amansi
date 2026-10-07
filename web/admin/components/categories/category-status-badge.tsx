import { Badge } from "@/components/ui/badge";
import type { CategoryStatus } from "@/lib/categories/category-status";

export function CategoryStatusBadge({ status }: { status: CategoryStatus }) {
  return <Badge variant={status === "ACTIVE" ? "default" : "secondary"}>{status === "ACTIVE" ? "Active" : "Inactive"}</Badge>;
}
