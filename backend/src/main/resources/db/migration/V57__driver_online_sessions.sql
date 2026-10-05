create table deliverydispatch.driver_online_session (
    id uuid primary key,
    driver_id uuid not null,
    started_at timestamptz not null,
    ended_at timestamptz,
    check (ended_at is null or ended_at >= started_at)
);

create unique index driver_online_session_one_open_idx
    on deliverydispatch.driver_online_session (driver_id) where ended_at is null;
create index driver_online_session_driver_started_idx
    on deliverydispatch.driver_online_session (driver_id, started_at desc);

grant select, insert, update, delete on deliverydispatch.driver_online_session to amansi_app;
grant select on deliverydispatch.driver_online_session to amansi_admin;
