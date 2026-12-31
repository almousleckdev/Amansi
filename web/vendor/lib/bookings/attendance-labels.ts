import type { AttendanceAction } from "./attendance-action";
import type { AttendanceFacts } from "./attendance-facts";

export const ATTENDANCE_ACTION_LABELS: Record<AttendanceAction, string> = {
  ARRIVED: "Customer arrived",
  NO_SHOW: "Did not come",
  LEFT: "Free the table",
  CLEAR: "Correct",
};

export function attendanceLabel({ attendance, leftAt, confirmedByCustomer }: AttendanceFacts): string {
  switch (attendance) {
    case null:
      return confirmedByCustomer ? "Confirmed" : "Expected";
    case "NO_SHOW":
      return "Did not come";
    case "ARRIVED":
      return leftAt === null ? "Here" : "Finished";
  }
}
