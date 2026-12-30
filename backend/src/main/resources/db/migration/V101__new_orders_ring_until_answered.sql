create table notifications.order_ring (
    order_id uuid primary key,
    business_id uuid not null,
    notification_id uuid not null,
    next_ring_at timestamptz not null
);

create index order_ring_next on notifications.order_ring (next_ring_at);
create index order_ring_business on notifications.order_ring (business_id);

grant select, insert, update, delete on notifications.order_ring to amansi_app;
grant select, update, delete on notifications.order_ring to amansi_admin;
