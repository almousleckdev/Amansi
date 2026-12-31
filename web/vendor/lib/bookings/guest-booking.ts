export type GuestBooking = {
  requestId: string;
  locationId: string;
  date: string;
  time: string;
  partySize: number;
  name: string;
  contactPhone: string;
  tableIds?: string[];
};
