create table notifications.call_device (
    account_id uuid primary key,
    app text not null check (app in ('CUSTOMER', 'RIDER')),
    platform text not null check (platform in ('ANDROID', 'IOS')),
    token text not null unique,
    apple_environment text check (apple_environment in ('SANDBOX', 'PRODUCTION')),
    session_id text not null,
    updated_at timestamptz not null,
    check ((platform = 'IOS') = (apple_environment is not null))
);

grant select, insert, update, delete on notifications.call_device to amansi_app;
grant select, delete on notifications.call_device to amansi_admin;
