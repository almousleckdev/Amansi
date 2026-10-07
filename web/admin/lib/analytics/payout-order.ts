export type PayoutOrder = {
  id: string;
  reference: string;
  locationName: string;
  status: string;
  foodSales: number;
  refunded: boolean;
  paidAt: string;
};
