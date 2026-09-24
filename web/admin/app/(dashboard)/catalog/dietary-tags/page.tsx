import { CategoryManagement } from "@/components/catalog/category-management";

export default function Page() {
  return (
    <CategoryManagement
      kind="DIETARY"
      title="Dietary tags"
      itemLabel="dietary tag"
      description="Dietary labels such as Vegetarian or Halal that describe what a business or product offers."
    />
  );
}
