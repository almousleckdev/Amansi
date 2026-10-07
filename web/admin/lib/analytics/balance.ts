export type Balance = {
  id: string;
  name: string;
  orders: number;
  grossFoodSales: number;
  refundedFoodSales: number;
  awaitingPayout: number;
  lastSaleAt: string;
};
