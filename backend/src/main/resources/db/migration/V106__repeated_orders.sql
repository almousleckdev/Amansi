alter table cartordering.orders
    add column request_id uuid;

create unique index orders_request_idx
    on cartordering.orders (customer_id, request_id) where request_id is not null;
