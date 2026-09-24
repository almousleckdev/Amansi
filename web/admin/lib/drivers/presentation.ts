import type { Permission } from "@/lib/permissions/permission";
import type { DriverAccountStatus, DriverAction } from "./types";

export const DRIVER_STATUS_LABELS: Record<DriverAccountStatus, string> = {
  PENDING_APPROVAL: "Pending approval",
  APPROVED: "Approved",
  SUSPENDED: "Suspended",
  REJECTED: "Rejected",
};

export const DRIVER_ACTIONS_BY_STATUS: Record<DriverAccountStatus, DriverAction[]> = {
  PENDING_APPROVAL: ["approve", "reject"],
  APPROVED: ["suspend"],
  SUSPENDED: ["approve"],
  REJECTED: [],
};

export const DRIVER_ACTION_PERMISSIONS: Record<DriverAction, Permission> = {
  approve: "DRIVER_APPROVE",
  reject: "DRIVER_REJECT",
  suspend: "DRIVER_SUSPEND",
};

export function actionCopy(action: DriverAction, status: DriverAccountStatus) {
  if (action === "approve" && status === "SUSPENDED") {
    return {
      label: "Reactivate",
      title: "Reactivate this driver?",
      description: "The driver can accept deliveries again.",
      destructive: false,
    };
  }
  const copy = {
    approve: {
      label: "Approve application",
      title: "Approve this driver?",
      description: "The driver gains access to the Driver app and can start accepting deliveries.",
      destructive: false,
    },
    reject: {
      label: "Reject",
      title: "Reject this application?",
      description: "The driver will not be able to use the Driver app. This cannot be undone from this panel.",
      destructive: true,
    },
    suspend: {
      label: "Suspend",
      title: "Suspend this driver?",
      description: "The driver loses access to the Driver app until reactivated.",
      destructive: true,
    },
  };
  return copy[action];
}

export const VEHICLE_LABELS: Record<string, string> = {
  BICYCLE: "Bicycle",
  MOTORCYCLE: "Motorcycle",
  CAR: "Car",
  TRICYCLE: "Tricycle",
  VAN: "Van",
};
