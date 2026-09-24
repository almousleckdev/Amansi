import { CategoryManagement } from "@/components/catalog/category-management";

export default function Page() {
  return (
    <CategoryManagement
      kind="CUISINE"
      title="Cuisine types"
      itemLabel="cuisine type"
      description="Cuisine types vendors pick when they register their business, such as Fast Food or African Food. Approved vendor suggestions are added here."
    />
  );
}
