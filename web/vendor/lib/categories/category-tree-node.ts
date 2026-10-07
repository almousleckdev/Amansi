export type CategoryTreeNode = {
  id: string;
  name: string;
  slug: string;
  description: string | null;
  iconUrl: string | null;
  imageUrl: string | null;
  businessTypes: string[];
  children: CategoryTreeNode[];
};
