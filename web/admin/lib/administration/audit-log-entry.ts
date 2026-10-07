export type AuditLogEntry = {
  id: string;
  actorId: string;
  actorUsername: string | null;
  action: string;
  resourceType: string;
  resourceId: string | null;
  result: "SUCCESS" | "FAILURE";
  occurredAt: string;
  correlationId: string | null;
};
