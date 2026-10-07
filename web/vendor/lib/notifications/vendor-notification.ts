export type VendorNotification = {
  id: string;
  type: string;
  params: Record<string, string>;
  createdAt: string;
  read: boolean;
};
