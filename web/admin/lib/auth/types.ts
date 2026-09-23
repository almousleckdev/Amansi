import type { Permission } from "@/lib/permissions/permission";

export type AdminProfile = {
  id: string;
  username: string;
  status: string;
  mustChangePassword: boolean;
  permissions: Permission[];
};

export type TokenPair = {
  accessToken: string;
  refreshToken: string;
};
