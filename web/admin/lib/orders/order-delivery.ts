export type OrderDelivery = {
  latitude: number;
  longitude: number;
  landmark: string;
  label: string | null;
  note: string | null;
  distanceMeters: number;
  recipientName: string | null;
  recipientPhone: string | null;
  street: string | null;
  neighborhood: string | null;
  city: string | null;
  buildingDetails: string | null;
};
