alter table notifications.device_token add column session_id text;

alter table notifications.device_token add column device_kind text not null
    generated always as (case when platform = 'WEB' then 'BROWSER' else 'PHONE' end) stored;

alter table notifications.device_token drop constraint device_token_pkey;
alter table notifications.device_token add primary key (account_id, device_kind);
