export type ReferralEvent = {
  type: string;
  actorType: "CUSTOMER" | "ADMIN" | "SYSTEM";
  actorId: string | null;
  detail: string | null;
  createdAt: string;
};
