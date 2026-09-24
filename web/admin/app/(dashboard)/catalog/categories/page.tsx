import { CategoryManagement } from "@/components/catalog/category-management";

export default function Page() {
  return (
    <CategoryManagement
      kind="MENU"
      title="Categories"
      itemLabel="category"
      description="Menu categories vendors assign to their products, such as Starters or Beverages. Deprecated categories can no longer be chosen for new products."
    />
  );
}
