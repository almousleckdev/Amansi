import type { Permission } from "@/lib/permissions/permission";
import type { DriverAccountStatus } from "./driver-account-status";
import type { DriverAction } from "./driver-action";

export const DRIVER_STATUS_LABELS: Record<DriverAccountStatus, string> = {
  PENDING_APPROVAL: "Pending approval",
  APPROVED: "Approved",
  SUSPENDED: "Suspended",
  REJECTED: "Rejected",
  DEACTIVATED: "Deactivated",
  DELETED: "Deleted",
};

export const DRIVER_ACTIONS_BY_STATUS: Record<DriverAccountStatus, DriverAction[]> = {
  PENDING_APPROVAL: ["approve", "reject"],
  APPROVED: ["suspend", "deactivate", "delete"],
  SUSPENDED: ["reactivate", "deactivate", "delete"],
  REJECTED: ["delete"],
  DEACTIVATED: ["delete"],
  DELETED: [],
};

export const DRIVER_ACTION_PERMISSIONS: Record<DriverAction, Permission> = {
  approve: "DRIVER_APPROVE",
  reject: "DRIVER_REJECT",
  suspend: "DRIVER_SUSPEND",
  reactivate: "DRIVER_REACTIVATE",
  deactivate: "DRIVER_DEACTIVATE",
  delete: "DRIVER_DELETE",
};

export const DRIVER_ACTIONS_REQUIRING_REASON: ReadonlySet<DriverAction> = new Set([
  "reject",
  "suspend",
  "deactivate",
  "delete",
]);

export const DRIVER_REASON_PLACEHOLDERS: Partial<Record<DriverAction, string>> = {
  reject: "e.g. Your driving licence photo is unreadable. Please upload a clearer photo.",
  suspend: "e.g. Several deliveries were reported as late. Contact support to resolve this.",
  deactivate: "e.g. Your account was closed at your request.",
  delete: "e.g. Confirmed fraud. Recorded in the audit log only.",
};

export const DRIVER_ACTION_COPY: Record<DriverAction, { label: string; title: string; description: string; destructive: boolean }> = {
  approve: {
    label: "Approve application",
    title: "Approve this driver?",
    description: "The driver gains access to the Driver app and can start accepting deliveries.",
    destructive: false,
  },
  reject: {
    label: "Reject",
    title: "Reject this application?",
    description: "The driver will not be able to use the Driver app. The reason below is shown to the driver.",
    destructive: true,
  },
  suspend: {
    label: "Suspend",
    title: "Suspend this driver?",
    description: "The driver loses access to the Driver app until reactivated. The reason below is shown to the driver.",
    destructive: true,
  },
  reactivate: {
    label: "Reactivate",
    title: "Reactivate this driver?",
    description: "The driver can accept deliveries again.",
    destructive: false,
  },
  deactivate: {
    label: "Deactivate",
    title: "Deactivate this driver?",
    description:
      "This ends the driver's participation on Naddina and cannot be reversed from this panel. The reason below is shown to the driver.",
    destructive: true,
  },
  delete: {
    label: "Delete",
    title: "Delete this driver?",
    description:
      "The driver is removed from the list and can no longer sign in, and the phone number cannot be used to register again. The driver only sees that the account was removed. This cannot be undone.",
    destructive: true,
  },
};

export const VEHICLE_LABELS: Record<string, string> = {
  BICYCLE: "Bicycle",
  MOTORCYCLE: "Motorcycle",
  CAR: "Car",
  TRICYCLE: "Tricycle",
  VAN: "Van",
};

export const WORK_TYPE_LABELS: Record<string, string> = {
  FULL_TIME: "Full-time",
  PART_TIME: "Part-time",
};

export const GENDER_LABELS: Record<string, string> = {
  FEMALE: "Female",
  MALE: "Male",
};

export function labelFor(labels: Record<string, string>, value: string | null | undefined): string | null {
  return value ? (labels[value] ?? value) : null;
}

export function documentsNeededFor(vehicleType: string | null | undefined): { licence: boolean; registration: boolean } {
  return { licence: vehicleType !== "BICYCLE", registration: vehicleType === "CAR" };
}

export function formatBirthDate(value: string | null | undefined): string | null {
  return value ? new Date(`${value}T00:00:00Z`).toLocaleDateString(undefined, { timeZone: "UTC" }) : null;
}
