create table platformadmin.admin_user (
    id uuid primary key,
    username text not null unique,
    password_hash text not null,
    status text not null,
    must_change_password boolean not null,
    failed_login_attempts integer not null,
    locked_until timestamptz,
    created_at timestamptz not null
);

create table platformadmin.role (
    id uuid primary key,
    name text not null unique,
    description text,
    created_at timestamptz not null
);

create table platformadmin.role_permission (
    role_id uuid not null references platformadmin.role (id),
    permission text not null,
    primary key (role_id, permission)
);

create table platformadmin.admin_user_role (
    admin_user_id uuid not null references platformadmin.admin_user (id),
    role_id uuid not null references platformadmin.role (id),
    primary key (admin_user_id, role_id)
);

create table platformadmin.audit_log (
    id uuid primary key,
    actor_id uuid not null,
    action text not null,
    resource_type text not null,
    resource_id text,
    result text not null,
    occurred_at timestamptz not null,
    correlation_id text,
    ip_address text,
    user_agent text,
    metadata text
);

create index audit_log_actor_id_idx on platformadmin.audit_log (actor_id);
create index audit_log_occurred_at_idx on platformadmin.audit_log (occurred_at);

create table platformadmin.category (
    id uuid primary key,
    kind text not null,
    name text not null,
    display_order integer not null,
    status text not null,
    created_at timestamptz not null
);

-- Admin-owned data: only the amansi_admin role (the RLS-bypass connection already used for
-- other platform-admin-driven operations) can touch it. amansi_app has no grant here at all,
-- which is the actual protection, not just an RBAC check at the application layer.
grant select, insert, update on
    platformadmin.admin_user, platformadmin.role, platformadmin.role_permission, platformadmin.admin_user_role
    to amansi_admin;

-- Append-only: no update/delete grant exists for anyone, on either role.
grant select, insert on platformadmin.audit_log to amansi_admin;

-- Category is public reference data every module reads (customer browsing, vendor registration),
-- so the regular tenant-facing connection pool needs it too. No delete — deprecate, don't remove.
grant select, insert, update on platformadmin.category to amansi_app;
grant select, insert, update on platformadmin.category to amansi_admin;
