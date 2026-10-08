alter table notifications.device_token add column business_id uuid;

alter table notifications.device_token drop constraint device_token_platform_check;
alter table notifications.device_token add constraint device_token_platform_check
    check (platform in ('ANDROID', 'IOS', 'WEB'));

create index device_token_business_idx on notifications.device_token (business_id) where business_id is not null;
