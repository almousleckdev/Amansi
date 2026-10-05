create table driveridentity.driver_support_request (
    id uuid primary key,
    driver_id uuid not null,
    category text not null check (category in (
        'DELIVERY_ISSUE', 'CUSTOMER_ISSUE', 'RESTAURANT_ISSUE', 'ACCIDENT', 'LOST_ORDER', 'OTHER')),
    delivery_task_id uuid,
    message text not null,
    status text not null check (status in ('OPEN', 'RESOLVED')),
    created_at timestamptz not null,
    resolved_at timestamptz,
    resolved_by uuid
);

create index driver_support_request_driver_idx on driveridentity.driver_support_request (driver_id, created_at desc);
create index driver_support_request_status_idx on driveridentity.driver_support_request (status, created_at);

grant select, insert, update on driveridentity.driver_support_request to amansi_app;
grant select on driveridentity.driver_support_request to amansi_admin;
