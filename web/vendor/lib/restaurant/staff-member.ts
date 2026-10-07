export type StaffMember = {
  id: string;
  phoneNumber: string;
  role: "OWNER" | "MANAGER" | "STAFF";
  active: boolean;
  createdAt: string;
};
