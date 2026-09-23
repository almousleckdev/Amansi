-- Table-level grants (V16) on platformadmin.category are not enough on their own: Postgres
-- also requires USAGE on the containing schema before any statement referencing objects in it
-- succeeds, regardless of table privileges. platformadmin's schema-level authorization is
-- amansi_admin only, so the tenant-facing pool never got this even though it was already
-- granted table access to the one table in that schema meant to be public.
grant usage on schema platformadmin to amansi_app;
