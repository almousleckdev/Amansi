create table notifications.device_token (
    account_id uuid primary key,
    token text not null unique,
    platform text not null check (platform in ('ANDROID', 'IOS')),
    locale text not null,
    updated_at timestamptz not null
);

grant select, insert, update, delete on notifications.device_token to amansi_app;
