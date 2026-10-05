create schema if not exists notifications authorization amansi_app;

create table notifications.notification (
    id uuid primary key,
    recipient_id uuid not null,
    type text not null,
    params jsonb not null default '{}'::jsonb,
    created_at timestamptz not null,
    read_at timestamptz
);

create index notification_recipient_created_idx on notifications.notification (recipient_id, created_at desc);
create index notification_recipient_unread_idx on notifications.notification (recipient_id) where read_at is null;

grant usage on schema notifications to amansi_app, amansi_admin;
grant select, insert, update on notifications.notification to amansi_app;
grant select on notifications.notification to amansi_admin;
