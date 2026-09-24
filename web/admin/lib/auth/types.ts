import type { Permission } from "@/lib/permissions/permission";

export type AdminProfile = {
  id: string;
  username: string;
  status: string;
  mustChangePassword: boolean;
  permissions: Permission[];
  displayName: string | null;
  email: string | null;
  phone: string | null;
  avatarUrl: string | null;
};

export type TokenPair = {
  accessToken: string;
  refreshToken: string;
};
