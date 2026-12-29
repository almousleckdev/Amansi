create table notifications.activity_device (
    account_id uuid primary key,
    token text not null unique,
    apple_environment text not null check (apple_environment in ('SANDBOX', 'PRODUCTION')),
    session_id text not null,
    updated_at timestamptz not null
);

create table notifications.order_activity (
    order_id uuid primary key,
    account_id uuid not null,
    token text unique,
    apple_environment text check (apple_environment in ('SANDBOX', 'PRODUCTION')),
    session_id text not null,
    updated_at timestamptz not null,
    check ((token is null) = (apple_environment is null))
);

create index order_activity_account on notifications.order_activity (account_id);
create index order_activity_updated on notifications.order_activity (updated_at);

grant select, insert, update, delete on notifications.activity_device, notifications.order_activity to amansi_app;
grant select, delete on notifications.activity_device, notifications.order_activity to amansi_admin;
