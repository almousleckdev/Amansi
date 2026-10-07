import { describe, expect, it } from "vitest";
import { activeAdminUserFilterCount, filterAdminUsers, filterRoles, rolesInUse } from "./filter";
import type { AdminRole } from "./admin-role";
import type { AdminUserSummary } from "./admin-user-summary";

const NOW = Date.parse("2026-09-26T12:00:00Z");

function user(overrides: Partial<AdminUserSummary>): AdminUserSummary {
  return {
    id: "u",
    username: "awa",
    status: "ACTIVE",
    mustChangePassword: false,
    lockedUntil: null,
    createdAt: "2026-09-01T00:00:00Z",
    roles: [],
    ...overrides,
  };
}

const SUPPORT = { id: "r1", name: "SUPPORT" };
const FINANCE = { id: "r2", name: "FINANCE" };
const USERS = [
  user({ id: "1", username: "awa", roles: [SUPPORT] }),
  user({ id: "2", username: "moussa", status: "SUSPENDED", roles: [FINANCE, SUPPORT] }),
  user({ id: "3", username: "kadi", lockedUntil: "2026-09-26T13:00:00Z" }),
  user({ id: "4", username: "old", lockedUntil: "2026-09-26T11:00:00Z" }),
];

describe("filterAdminUsers", () => {
  const NONE = { status: "ALL" as const, roleId: "ALL", search: "" };

  it("filters by status, and a lock that has expired no longer counts", () => {
    expect(filterAdminUsers(USERS, { ...NONE, status: "SUSPENDED" }, NOW).map((item) => item.id)).toEqual(["2"]);
    expect(filterAdminUsers(USERS, { ...NONE, status: "LOCKED" }, NOW).map((item) => item.id)).toEqual(["3"]);
  });

  it("filters by a role the user holds among others", () => {
    expect(filterAdminUsers(USERS, { ...NONE, roleId: "r1" }, NOW).map((item) => item.id)).toEqual(["1", "2"]);
  });

  it("searches the username ignoring case", () => {
    expect(filterAdminUsers(USERS, { ...NONE, search: "MOUS" }, NOW).map((item) => item.id)).toEqual(["2"]);
  });

  it("counts the filters that are on", () => {
    expect(activeAdminUserFilterCount(NONE)).toBe(0);
    expect(activeAdminUserFilterCount({ status: "LOCKED", roleId: "r1", search: "a" })).toBe(3);
  });
});

describe("role helpers", () => {
  it("lists each role in use once, sorted by name", () => {
    expect(rolesInUse(USERS).map((role) => role.name)).toEqual(["FINANCE", "SUPPORT"]);
  });

  it("searches roles by name or description", () => {
    const roles: AdminRole[] = [
      { id: "1", name: "SUPPORT", description: "Answers customers", permissions: [] },
      { id: "2", name: "FINANCE", description: null, permissions: [] },
    ];

    expect(filterRoles(roles, "answers").map((role) => role.id)).toEqual(["1"]);
    expect(filterRoles(roles, "fin").map((role) => role.id)).toEqual(["2"]);
    expect(filterRoles(roles, "").length).toBe(2);
  });
});
